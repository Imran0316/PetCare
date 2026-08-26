import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../models/pawfectcare_models.dart';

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
    final id = appointment.appId.isEmpty ? _uuid.v4() : appointment.appId;
    final newAppt = Appointment(
      appId: id,
      ownerId: appointment.ownerId,
      vetId: appointment.vetId,
      petId: appointment.petId,
      dateTime: appointment.dateTime,
      reason: appointment.reason,
      status: appointment.status,
    );
    await _appointments.doc(id).set(newAppt.toMap());
    return id;
  }

  Future<void> updateAppointment(Appointment appointment) => _appointments
      .doc(appointment.appId)
      .set(appointment.toMap(), SetOptions(merge: true));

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
    );
    await _medicalRecords.doc(id).set(newRecord.toMap());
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

  Future<void> addNotification({
    required String userId,
    required String title,
    required String body,
  }) {
    return _notifications.add({
      'userId': userId,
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

  // ── Generic helpers ────────────────────────────────────────────────
  Future<void> deleteDocument(String collection, String docId) =>
      _firestore.collection(collection).doc(docId).delete();
}
