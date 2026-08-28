import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../models/pawfectcare_models.dart';
import 'notification_service.dart';

const _uuid = Uuid();

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static Future<void> configureOfflinePersistence() async {
    try {
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
      );
    } catch (_) {
      // Persistence may already be configured by the platform.
    }
  }

  // ── Collection references ──────────────────────────────────────────
  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get _pets =>
      _firestore.collection('pets');

  CollectionReference<Map<String, dynamic>> get _appointments =>
      _firestore.collection('appointments');

  CollectionReference<Map<String, dynamic>> get _medicalRecords =>
      _firestore.collection('medicalRecords');

  CollectionReference<Map<String, dynamic>> get _shelterListings =>
      _firestore.collection('shelterListings');

  CollectionReference<Map<String, dynamic>> get _storeServices =>
      _firestore.collection('storeServices');

  CollectionReference<Map<String, dynamic>> get _adoptionRequests =>
      _firestore.collection('adoptionRequests');

  CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection('notifications');

  CollectionReference<Map<String, dynamic>> get _feedback =>
      _firestore.collection('feedback');

  CollectionReference<Map<String, dynamic>> get _serviceBookings =>
      _firestore.collection('serviceBookings');

  CollectionReference<Map<String, dynamic>> get _wishlist =>
      _firestore.collection('wishlist');

  CollectionReference<Map<String, dynamic>> get _contactRequests =>
      _firestore.collection('contactRequests');

  // ── Users ──────────────────────────────────────────────────────────
  Future<void> saveUser(User user) => _users.doc(user.uid).set(user.toMap());

  Future<DocumentSnapshot<Map<String, dynamic>>> getUser(String uid) =>
      _users.doc(uid).get();

  // ── Pets (scoped to owner) ─────────────────────────────────────────
  /// Save a new pet. Generates an ID if petId is empty.
  Future<String> savePet(Pet pet) async {
    final id = pet.petId.isEmpty ? _uuid.v4() : pet.petId;
    final newPet = Pet(
      petId: id,
      ownerId: pet.ownerId,
      name: pet.name,
      species: pet.species,
      breed: pet.breed,
      age: pet.age,
      gender: pet.gender,
      photoUrl: pet.photoUrl,
      weightKg: pet.weightKg,
      heightCm: pet.heightCm,
    );
    await _pets.doc(id).set(newPet.toMap());
    return id;
  }

  Future<void> updatePet(Pet pet) =>
      _pets.doc(pet.petId).set(pet.toMap(), SetOptions(merge: true));

  Future<void> deletePet(String petId) => _pets.doc(petId).delete();

  /// Watch only the pets belonging to a specific user (data isolation).
  Stream<List<Pet>> watchPetsForUser(String ownerId) {
    return _pets
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Pet.fromMap(doc.data())).toList(),
        );
  }

  /// Watch a single pet.
  Stream<Pet?> watchPet(String petId) {
    return _pets
        .doc(petId)
        .snapshots()
        .map((doc) => doc.exists ? Pet.fromMap(doc.data()!) : null);
  }

  // ── Appointments (scoped to owner) ─────────────────────────────────
  Future<String> saveAppointment(Appointment appointment) async {
    if (!appointment.dateTime.isAfter(DateTime.now())) {
      throw ArgumentError('Appointment time must be in the future.');
    }
    final existing = await _appointments
        .where('vetId', isEqualTo: appointment.vetId)
        .get();
    final conflicting = existing.docs.any((document) {
      final item = Appointment.fromMap(document.data());
      return item.appId != appointment.appId &&
          item.status.toLowerCase() != 'cancelled' &&
          item.status.toLowerCase() != 'rejected' &&
          item.dateTime.isAtSameMomentAs(appointment.dateTime);
    });
    if (conflicting) {
      throw StateError(
        'That veterinarian already has an appointment at this time.',
      );
    }
    final id = appointment.appId.isEmpty ? _uuid.v4() : appointment.appId;
    final newAppt = Appointment(
      appId: id,
      ownerId: appointment.ownerId,
      vetId: appointment.vetId,
      petId: appointment.petId,
      dateTime: appointment.dateTime,
      reason: appointment.reason,
      status: appointment.status,
      notes: appointment.notes,
    );
    await _appointments.doc(id).set(newAppt.toMap());

    // Schedule reminders for the pet owner and vet
    await _scheduleAppointmentReminders(newAppt);

    return id;
  }

  Future<void> updateAppointment(Appointment appointment) => _appointments
      .doc(appointment.appId)
      .set(appointment.toMap(), SetOptions(merge: true));

  Future<void> updateAppointmentStatus({
    required Appointment appointment,
    required String status,
    required String actorId,
  }) async {
    final reference = _appointments.doc(appointment.appId);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) throw StateError('Appointment no longer exists.');
      final current = Appointment.fromMap(snapshot.data()!);
      if (current.ownerId != actorId && current.vetId != actorId) {
        throw StateError('You cannot update this appointment.');
      }
      if (current.status.toLowerCase() == 'cancelled' ||
          current.status.toLowerCase() == 'rejected') {
        throw StateError('This appointment is already closed.');
      }
      transaction.update(reference, {'status': status});
    });

    // Cancel reminders if appointment is cancelled or rejected
    if (status.toLowerCase() == 'cancelled' ||
        status.toLowerCase() == 'rejected') {
      await NotificationService.instance.cancelAppointmentReminders(
        appointment.appId,
      );
    }

    await addNotification(
      userId: actorId == appointment.ownerId
          ? appointment.vetId
          : appointment.ownerId,
      sourceId: actorId,
      title: 'Appointment $status',
      body: 'The appointment status is now $status.',
    );
  }

  /// Schedule local reminders for an appointment (1 day before for owner,
  /// 1 hour before for vet).
  Future<void> _scheduleAppointmentReminders(Appointment appt) async {
    try {
      // Fetch owner and vet names for the notification body
      final ownerDoc = await _users.doc(appt.ownerId).get();
      final vetDoc = await _users.doc(appt.vetId).get();
      final ownerName = ownerDoc.data()?['name'] as String? ?? 'Pet owner';
      final vetName = vetDoc.data()?['name'] as String? ?? 'Veterinarian';

      await NotificationService.instance.scheduleAppointmentReminders(
        appointmentId: appt.appId,
        dateTime: appt.dateTime,
        ownerName: ownerName,
        vetName: vetName,
      );
    } catch (_) {
      // Reminder scheduling is best-effort
    }
  }

  Future<void> deleteAppointment(String appId) =>
      _appointments.doc(appId).delete();

  Stream<List<Appointment>> watchAppointmentsForUser(String ownerId) {
    return _appointments
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Appointment.fromMap(doc.data()))
              .toList(),
        );
  }

  Stream<List<User>> watchVeterinarians() {
    return _users
        .where('role', isEqualTo: 'veterinarian')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
            final data = doc.data();
            return User(
              uid: data['uid'] as String? ?? doc.id,
              name: data['name'] as String? ?? 'Veterinarian',
              email: data['email'] as String? ?? '',
              role: data['role'] as String? ?? 'veterinarian',
              phone: data['phone'] as String? ?? '',
            );
          }).toList(),
        );
  }

  /// Watch appointments assigned to a veterinarian.
  Stream<List<Appointment>> watchAppointmentsForVet(String vetId) {
    return _appointments
        .where('vetId', isEqualTo: vetId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Appointment.fromMap(doc.data()))
              .toList(),
        );
  }

  // ── Medical Records (scoped to pet) ────────────────────────────────
  Future<String> saveMedicalRecord(MedicalRecord record) async {
    final id = record.recordId.isEmpty ? _uuid.v4() : record.recordId;
    final newRecord = MedicalRecord(
      recordId: id,
      petId: record.petId,
      vetId: record.vetId,
      visitDate: record.visitDate,
      diagnosis: record.diagnosis,
      prescription: record.prescription,
      recordType: record.recordType,
      nextDueDate: record.nextDueDate,
      treatmentNotes: record.treatmentNotes,
    );
    await _medicalRecords.doc(id).set(newRecord.toMap());
    if (record.nextDueDate != null) {
      // Schedule reminder 3 days before due date
      await NotificationService.instance.scheduleReminder(
        id: id.hashCode.abs(),
        date: record.nextDueDate!.subtract(const Duration(days: 3)),
        title: '${record.recordType} reminder',
        body:
            'Your pet\'s ${record.recordType.toLowerCase()} is due on '
            '${record.nextDueDate!.day}/${record.nextDueDate!.month}/${record.nextDueDate!.year}.',
      );
      // Also schedule a day-before reminder
      await NotificationService.instance.scheduleReminder(
        id: id.hashCode.abs() + 2,
        date: record.nextDueDate!.subtract(const Duration(days: 1)),
        title: 'Upcoming ${record.recordType}',
        body:
            'Tomorrow is the due date for your pet\'s '
            '${record.recordType.toLowerCase()} follow-up.',
      );
    }
    return id;
  }

  Stream<List<MedicalRecord>> watchMedicalRecordsForPet(String petId) {
    return _medicalRecords
        .where('petId', isEqualTo: petId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => MedicalRecord.fromMap(doc.data()))
              .toList(),
        );
  }

  Future<void> deleteMedicalRecord(String recordId) =>
      _medicalRecords.doc(recordId).delete();

  // ── Shelter Listings (scoped to shelter) ───────────────────────────
  Future<String> saveShelterListing(ShelterListing listing) async {
    final id = listing.listingId.isEmpty ? _uuid.v4() : listing.listingId;
    final newListing = ShelterListing(
      listingId: id,
      shelterId: listing.shelterId,
      type: listing.type,
      photoUrl: listing.photoUrl,
      isAdopted: listing.isAdopted,
    );
    await _shelterListings.doc(id).set(newListing.toMap());
    return id;
  }

  Future<void> updateShelterListing(ShelterListing listing) => _shelterListings
      .doc(listing.listingId)
      .set(listing.toMap(), SetOptions(merge: true));

  Future<void> deleteShelterListing(String listingId) =>
      _shelterListings.doc(listingId).delete();

  Stream<List<ShelterListing>> watchListingsForShelter(String shelterId) {
    return _shelterListings
        .where('shelterId', isEqualTo: shelterId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ShelterListing.fromMap(doc.data()))
              .toList(),
        );
  }

  /// Watch all available (not adopted) listings — for public browsing.
  Stream<List<ShelterListing>> watchAllAvailableListings() {
    return _shelterListings
        .where('isAdopted', isEqualTo: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ShelterListing.fromMap(doc.data()))
              .toList(),
        );
  }

  Future<String> saveAdoptionRequest(AdoptionRequest request) async {
    final id = request.requestId.isEmpty ? _uuid.v4() : request.requestId;
    final saved = AdoptionRequest(
      requestId: id,
      listingId: request.listingId,
      shelterId: request.shelterId,
      ownerId: request.ownerId,
      status: request.status,
      createdAt: request.createdAt,
    );
    await _adoptionRequests.doc(id).set(saved.toMap());
    return id;
  }

  Future<void> updateAdoptionRequest(AdoptionRequest request) =>
      _adoptionRequests
          .doc(request.requestId)
          .set(request.toMap(), SetOptions(merge: true));

  Future<void> approveAdoptionRequest(String requestId) async {
    final requestReference = _adoptionRequests.doc(requestId);
    String listingId = '';
    String ownerId = '';
    String shelterId = '';

    await _firestore.runTransaction((transaction) async {
      final requestSnapshot = await transaction.get(requestReference);
      if (!requestSnapshot.exists) {
        throw StateError('This adoption request no longer exists.');
      }

      final requestData = requestSnapshot.data()!;
      listingId = requestData['listingId'] as String? ?? '';
      ownerId = requestData['ownerId'] as String? ?? '';
      shelterId = requestData['shelterId'] as String? ?? '';
      if (listingId.isEmpty) {
        throw StateError('This adoption request has no listing.');
      }
      if ((requestData['status'] as String? ?? 'pending') != 'pending') {
        throw StateError('This adoption request has already been processed.');
      }

      final listingReference = _shelterListings.doc(listingId);
      final listingSnapshot = await transaction.get(listingReference);
      if (!listingSnapshot.exists || listingSnapshot.data() == null) {
        throw StateError('The adoption listing no longer exists.');
      }
      if (listingSnapshot.data()!['isAdopted'] == true) {
        throw StateError('This pet has already been adopted.');
      }

      transaction.update(requestReference, {'status': 'approved'});
      transaction.update(listingReference, {'isAdopted': true});
    });

    final otherPending = await _adoptionRequests
        .where('listingId', isEqualTo: listingId)
        .where('status', isEqualTo: 'pending')
        .get();
    final batch = _firestore.batch();
    for (final document in otherPending.docs) {
      batch.update(document.reference, {'status': 'rejected'});
    }
    await batch.commit();
    await addNotification(
      userId: ownerId,
      sourceId: shelterId,
      title: 'Adoption request approved',
      body: 'Your adoption request has been approved by the shelter.',
    );
  }

  Stream<List<AdoptionRequest>> watchRequestsForShelter(String shelterId) =>
      _adoptionRequests
          .where('shelterId', isEqualTo: shelterId)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map((doc) => AdoptionRequest.fromMap(doc.data()))
                .toList(),
          );

  Stream<List<AdoptionRequest>> watchRequestsForOwner(String ownerId) =>
      _adoptionRequests
          .where('ownerId', isEqualTo: ownerId)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map((doc) => AdoptionRequest.fromMap(doc.data()))
                .toList(),
          );

  Stream<List<Map<String, dynamic>>> watchNotifications(String userId) {
    return _notifications.where('userId', isEqualTo: userId).snapshots().map((
      snapshot,
    ) {
      final notifications = snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
      notifications.sort((a, b) {
        final left = a['createdAt'];
        final right = b['createdAt'];
        if (left is Timestamp && right is Timestamp) {
          return right.compareTo(left);
        }
        return 0;
      });
      return notifications;
    });
  }

  Future<void> submitFeedback({
    required String userId,
    required String type,
    required String message,
  }) {
    return _feedback.add({
      'userId': userId,
      'type': type,
      'message': message,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> submitContactRequest({
    required String userId,
    required String type,
    required String message,
  }) {
    return _contactRequests.add({
      'userId': userId,
      'type': type,
      'message': message,
      'status': 'open',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> addNotification({
    required String userId,
    required String title,
    required String body,
    String? sourceId,
  }) {
    return _notifications.add({
      'userId': userId,
      if (sourceId != null) 'sourceId': sourceId,
      'title': title,
      'body': body,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ── Store Services (scoped to store owner) ─────────────────────────
  Future<String> saveStoreService(StoreService service) async {
    final id = service.serviceId.isEmpty ? _uuid.v4() : service.serviceId;
    final newService = StoreService(
      serviceId: id,
      storeOwnerId: service.storeOwnerId,
      name: service.name,
      description: service.description,
      price: service.price,
      category: service.category,
      clickCount: service.clickCount,
      externalUrl: service.externalUrl,
      imageUrl: service.imageUrl,
    );
    await _storeServices.doc(id).set(newService.toMap());
    return id;
  }

  Future<void> updateStoreService(StoreService service) => _storeServices
      .doc(service.serviceId)
      .set(service.toMap(), SetOptions(merge: true));

  Future<void> deleteStoreService(String serviceId) =>
      _storeServices.doc(serviceId).delete();

  Stream<List<StoreService>> watchServicesForStore(String storeOwnerId) {
    return _storeServices
        .where('storeOwnerId', isEqualTo: storeOwnerId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => StoreService.fromMap(doc.data()))
              .toList(),
        );
  }

  Stream<List<StoreService>> watchAllStoreServices() {
    return _storeServices.snapshots().map(
      (snapshot) =>
          snapshot.docs.map((doc) => StoreService.fromMap(doc.data())).toList(),
    );
  }

  /// Increment the click count for a store service.
  Future<void> trackServiceClick(String serviceId) async {
    await _storeServices.doc(serviceId).update({
      'clickCount': FieldValue.increment(1),
    });
  }

  // ── Service Bookings ─────────────────────────────────────────────
  Future<String> saveServiceBooking(ServiceBooking booking) async {
    final id = booking.bookingId.isEmpty ? _uuid.v4() : booking.bookingId;
    final saved = ServiceBooking(
      bookingId: id,
      serviceId: booking.serviceId,
      serviceName: booking.serviceName,
      serviceCategory: booking.serviceCategory,
      servicePrice: booking.servicePrice,
      storeOwnerId: booking.storeOwnerId,
      ownerId: booking.ownerId,
      petId: booking.petId,
      petName: booking.petName,
      preferredDate: booking.preferredDate,
      notes: booking.notes,
      status: 'pending',
      createdAt: DateTime.now(),
    );
    await _serviceBookings.doc(id).set(saved.toMap());

    // Notify the store owner
    await addNotification(
      userId: booking.storeOwnerId,
      sourceId: booking.ownerId,
      title: 'New service booking',
      body: '${booking.petName} is booked for ${booking.serviceName} on '
          '${booking.preferredDate.day}/${booking.preferredDate.month}/${booking.preferredDate.year}.',
    );

    return id;
  }

  Stream<List<ServiceBooking>> watchBookingsForStore(String storeOwnerId) {
    return _serviceBookings
        .where('storeOwnerId', isEqualTo: storeOwnerId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ServiceBooking.fromMap(doc.data()))
              .toList(),
        );
  }

  Stream<List<ServiceBooking>> watchBookingsForOwner(String ownerId) {
    return _serviceBookings
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ServiceBooking.fromMap(doc.data()))
              .toList(),
        );
  }

  Future<void> updateBookingStatus(String bookingId, String status) async {
    await _serviceBookings.doc(bookingId).update({'status': status});
  }

  CollectionReference<Map<String, dynamic>> get _blogBookmarks =>
      _firestore.collection('blogBookmarks');

  CollectionReference<Map<String, dynamic>> get _successStories =>
      _firestore.collection('successStories');

  // ── Wishlist (scoped to user) ─────────────────────────────────────
  Future<void> addToWishlist(WishlistItem item) async {
    // Check if already in wishlist
    final existing = await _wishlist
        .where('userId', isEqualTo: item.userId)
        .where('serviceId', isEqualTo: item.serviceId)
        .get();
    if (existing.docs.isNotEmpty) return; // Already wishlisted

    final id = _uuid.v4();
    final wishlistItem = WishlistItem(
      wishlistId: id,
      userId: item.userId,
      serviceId: item.serviceId,
      serviceName: item.serviceName,
      serviceCategory: item.serviceCategory,
      servicePrice: item.servicePrice,
      serviceDescription: item.serviceDescription,
      addedAt: DateTime.now(),
    );
    await _wishlist.doc(id).set(wishlistItem.toMap());
  }

  Future<void> removeFromWishlist(String wishlistId) async {
    await _wishlist.doc(wishlistId).delete();
  }

  Stream<List<WishlistItem>> watchWishlistForUser(String userId) {
    return _wishlist
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => WishlistItem.fromMap(doc.data()))
              .toList(),
        );
  }

  /// Check if a specific service is in the user's wishlist.
  Stream<bool> isServiceWishlisted(String userId, String serviceId) {
    return _wishlist
        .where('userId', isEqualTo: userId)
        .where('serviceId', isEqualTo: serviceId)
        .snapshots()
        .map((snapshot) => snapshot.docs.isNotEmpty);
  }

  // ── Vet Availability ──────────────────────────────────────────────
  Future<void> saveVetAvailability({
    required String vetId,
    required Map<String, bool> availableDays,
    required String startTime,
    required String endTime,
  }) async {
    await _users.doc(vetId).set({
      'availability': {
        'availableDays': availableDays,
        'startTime': startTime,
        'endTime': endTime,
      },
    }, SetOptions(merge: true));
  }

  Stream<Map<String, dynamic>?> watchVetAvailability(String vetId) {
    return _users.doc(vetId).snapshots().map((doc) {
      if (!doc.exists) return null;
      final data = doc.data();
      return data?['availability'] as Map<String, dynamic>?;
    });
  }

  // ── Success Stories (scoped to shelter) ─────────────────────────
  Future<String> saveSuccessStory(SuccessStory story) async {
    final id = story.storyId.isEmpty ? _uuid.v4() : story.storyId;
    final saved = SuccessStory(
      storyId: id,
      shelterId: story.shelterId,
      petName: story.petName,
      adopterName: story.adopterName,
      story: story.story,
      photoUrl: story.photoUrl,
      createdAt: story.createdAt ?? DateTime.now(),
    );
    await _successStories.doc(id).set(saved.toMap());
    return id;
  }

  Future<void> deleteSuccessStory(String storyId) async {
    await _successStories.doc(storyId).delete();
  }

  Stream<List<SuccessStory>> watchStoriesForShelter(String shelterId) {
    return _successStories
        .where('shelterId', isEqualTo: shelterId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => SuccessStory.fromMap(doc.data()))
              .toList(),
        );
  }

  Stream<List<SuccessStory>> watchAllSuccessStories() {
    return _successStories.snapshots().map(
      (snapshot) =>
          snapshot.docs.map((doc) => SuccessStory.fromMap(doc.data())).toList(),
    );
  }

  // ── Blog Bookmarks (scoped to user) ──────────────────────────────
  Future<void> addBookmark(BlogBookmark bookmark) async {
    // Check if already bookmarked
    final existing = await _blogBookmarks
        .where('userId', isEqualTo: bookmark.userId)
        .where('articleTitle', isEqualTo: bookmark.articleTitle)
        .get();
    if (existing.docs.isNotEmpty) return; // Already bookmarked

    final id = _uuid.v4();
    final item = BlogBookmark(
      bookmarkId: id,
      userId: bookmark.userId,
      articleTitle: bookmark.articleTitle,
      articleCategory: bookmark.articleCategory,
      savedAt: DateTime.now(),
    );
    await _blogBookmarks.doc(id).set(item.toMap());
  }

  Future<void> removeBookmark(String bookmarkId) async {
    await _blogBookmarks.doc(bookmarkId).delete();
  }

  Stream<List<BlogBookmark>> watchBookmarksForUser(String userId) {
    return _blogBookmarks
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => BlogBookmark.fromMap(doc.data()))
              .toList(),
        );
  }

  Stream<bool> isArticleBookmarked(String userId, String articleTitle) {
    return _blogBookmarks
        .where('userId', isEqualTo: userId)
        .where('articleTitle', isEqualTo: articleTitle)
        .snapshots()
        .map((snapshot) => snapshot.docs.isNotEmpty);
  }

  // ── Generic helpers ────────────────────────────────────────────────
  Future<void> deleteDocument(String collection, String docId) =>
      _firestore.collection(collection).doc(docId).delete();
}
