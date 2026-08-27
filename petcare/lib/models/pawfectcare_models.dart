class User {
  const User({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.phone,
  });

  final String uid;
  final String name;
  final String email;
  final String role;
  final String phone;

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      uid: map['uid'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      role: map['role'] as String,
      phone: map['phone'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role,
      'phone': phone,
    };
  }
}

class Pet {
  const Pet({
    required this.petId,
    required this.ownerId,
    required this.name,
    required this.species,
    required this.breed,
    required this.age,
    required this.gender,
    required this.photoUrl,
    this.weightKg,
    this.heightCm,
  });

  final String petId;
  final String ownerId;
  final String name;
  final String species;
  final String breed;
  final int age;
  final String gender;
  final String photoUrl;
  final double? weightKg;
  final double? heightCm;

  factory Pet.fromMap(Map<String, dynamic> map) {
    return Pet(
      petId: map['petId'] as String,
      ownerId: map['ownerId'] as String,
      name: map['name'] as String,
      species: map['species'] as String,
      breed: map['breed'] as String? ?? '',
      age: (map['age'] as num?)?.toInt() ?? 0,
      gender: map['gender'] as String? ?? '',
      photoUrl: map['photoUrl'] as String? ?? '',
      weightKg: (map['weightKg'] as num?)?.toDouble(),
      heightCm: (map['heightCm'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'petId': petId,
      'ownerId': ownerId,
      'name': name,
      'species': species,
      'breed': breed,
      'age': age,
      'gender': gender,
      'photoUrl': photoUrl,
      'weightKg': weightKg,
      'heightCm': heightCm,
    };
  }
}

class Appointment {
  const Appointment({
    required this.appId,
    required this.ownerId,
    required this.vetId,
    required this.petId,
    required this.dateTime,
    required this.reason,
    required this.status,
    this.notes = '',
  });

  final String appId;
  final String ownerId;
  final String vetId;
  final String petId;
  final DateTime dateTime;
  final String reason;
  final String status;
  final String notes;

  factory Appointment.fromMap(Map<String, dynamic> map) {
    return Appointment(
      appId: map['appId'] as String,
      ownerId: map['ownerId'] as String,
      vetId: map['vetId'] as String? ?? '',
      petId: map['petId'] as String,
      dateTime: _dateTimeFromMap(map['dateTime']),
      reason: map['reason'] as String? ?? '',
      status: map['status'] as String? ?? 'pending',
      notes: map['notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'appId': appId,
      'ownerId': ownerId,
      'vetId': vetId,
      'petId': petId,
      'dateTime': dateTime,
      'reason': reason,
      'status': status,
      'notes': notes,
    };
  }
}

class MedicalRecord {
  const MedicalRecord({
    required this.recordId,
    required this.petId,
    required this.vetId,
    required this.visitDate,
    required this.diagnosis,
    required this.prescription,
    this.recordType = 'General',
    this.nextDueDate,
    this.treatmentNotes = '',
  });

  final String recordId;
  final String petId;
  final String vetId;
  final DateTime visitDate;
  final String diagnosis;
  final String prescription;
  final String recordType;
  final DateTime? nextDueDate;
  final String treatmentNotes;

  factory MedicalRecord.fromMap(Map<String, dynamic> map) {
    return MedicalRecord(
      recordId: map['recordId'] as String,
      petId: map['petId'] as String,
      vetId: map['vetId'] as String? ?? '',
      visitDate: _dateTimeFromMap(map['visitDate']),
      diagnosis: map['diagnosis'] as String? ?? '',
      prescription: map['prescription'] as String? ?? '',
      recordType: map['recordType'] as String? ?? 'General',
      nextDueDate: _nullableDateTimeFromMap(map['nextDueDate']),
      treatmentNotes: map['treatmentNotes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'recordId': recordId,
      'petId': petId,
      'vetId': vetId,
      'visitDate': visitDate,
      'diagnosis': diagnosis,
      'prescription': prescription,
      'recordType': recordType,
      'nextDueDate': nextDueDate,
      'treatmentNotes': treatmentNotes,
    };
  }
}

class ShelterListing {
  const ShelterListing({
    required this.listingId,
    required this.shelterId,
    required this.type,
    required this.photoUrl,
    required this.isAdopted,
    this.age = 0,
    this.gender = '',
    this.healthStatus = '',
    this.description = '',
  });

  final String listingId;
  final String shelterId;
  final String type;
  final String photoUrl;
  final bool isAdopted;
  final int age;
  final String gender;
  final String healthStatus;
  final String description;

  factory ShelterListing.fromMap(Map<String, dynamic> map) {
    return ShelterListing(
      listingId: map['listingId'] as String,
      shelterId: map['shelterId'] as String,
      type: map['type'] as String,
      photoUrl: map['photoUrl'] as String? ?? '',
      isAdopted: map['isAdopted'] as bool? ?? false,
      age: (map['age'] as num?)?.toInt() ?? 0,
      gender: map['gender'] as String? ?? '',
      healthStatus: map['healthStatus'] as String? ?? '',
      description: map['description'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'listingId': listingId,
      'shelterId': shelterId,
      'type': type,
      'photoUrl': photoUrl,
      'isAdopted': isAdopted,
      'age': age,
      'gender': gender,
      'healthStatus': healthStatus,
      'description': description,
    };
  }
}

class AdoptionRequest {
  const AdoptionRequest({
    required this.requestId,
    required this.listingId,
    required this.shelterId,
    required this.ownerId,
    required this.status,
    required this.createdAt,
  });

  final String requestId;
  final String listingId;
  final String shelterId;
  final String ownerId;
  final String status;
  final DateTime createdAt;

  factory AdoptionRequest.fromMap(Map<String, dynamic> map) {
    return AdoptionRequest(
      requestId: map['requestId'] as String,
      listingId: map['listingId'] as String,
      shelterId: map['shelterId'] as String,
      ownerId: map['ownerId'] as String,
      status: map['status'] as String? ?? 'pending',
      createdAt: _dateTimeFromMap(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
    'requestId': requestId,
    'listingId': listingId,
    'shelterId': shelterId,
    'ownerId': ownerId,
    'status': status,
    'createdAt': createdAt,
  };
}

class ServiceBooking {
  const ServiceBooking({
    required this.bookingId,
    required this.serviceId,
    required this.serviceName,
    required this.serviceCategory,
    required this.servicePrice,
    required this.storeOwnerId,
    required this.ownerId,
    required this.petId,
    required this.petName,
    required this.preferredDate,
    this.notes = '',
    this.status = 'pending',
    this.createdAt,
  });

  final String bookingId;
  final String serviceId;
  final String serviceName;
  final String serviceCategory;
  final double servicePrice;
  final String storeOwnerId;
  final String ownerId;
  final String petId;
  final String petName;
  final DateTime preferredDate;
  final String notes;
  final String status;
  final DateTime? createdAt;

  factory ServiceBooking.fromMap(Map<String, dynamic> map) {
    return ServiceBooking(
      bookingId: map['bookingId'] as String,
      serviceId: map['serviceId'] as String,
      serviceName: map['serviceName'] as String,
      serviceCategory: map['serviceCategory'] as String? ?? '',
      servicePrice: (map['servicePrice'] as num?)?.toDouble() ?? 0.0,
      storeOwnerId: map['storeOwnerId'] as String,
      ownerId: map['ownerId'] as String,
      petId: map['petId'] as String,
      petName: map['petName'] as String? ?? '',
      preferredDate: _dateTimeFromMap(map['preferredDate']),
      notes: map['notes'] as String? ?? '',
      status: map['status'] as String? ?? 'pending',
      createdAt: _nullableDateTimeFromMap(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'serviceCategory': serviceCategory,
      'servicePrice': servicePrice,
      'storeOwnerId': storeOwnerId,
      'ownerId': ownerId,
      'petId': petId,
      'petName': petName,
      'preferredDate': preferredDate,
      'notes': notes,
      'status': status,
      'createdAt': createdAt,
    };
  }
}

class StoreService {
  const StoreService({
    required this.serviceId,
    required this.storeOwnerId,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    this.clickCount = 0,
    this.externalUrl = '',
    this.imageUrl = '',
  });

  final String serviceId;
  final String storeOwnerId;
  final String name;
  final String description;
  final double price;
  final String category;
  final int clickCount;
  final String externalUrl;
  final String imageUrl;

  factory StoreService.fromMap(Map<String, dynamic> map) {
    return StoreService(
      serviceId: map['serviceId'] as String,
      storeOwnerId: map['storeOwnerId'] as String,
      name: map['name'] as String,
      description: map['description'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      category: map['category'] as String? ?? 'General',
      clickCount: (map['clickCount'] as num?)?.toInt() ?? 0,
      externalUrl: map['externalUrl'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'serviceId': serviceId,
      'storeOwnerId': storeOwnerId,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'clickCount': clickCount,
      'externalUrl': externalUrl,
      'imageUrl': imageUrl,
    };
  }
}

class WishlistItem {
  const WishlistItem({
    required this.wishlistId,
    required this.userId,
    required this.serviceId,
    required this.serviceName,
    required this.serviceCategory,
    required this.servicePrice,
    this.serviceDescription = '',
    this.addedAt,
  });

  final String wishlistId;
  final String userId;
  final String serviceId;
  final String serviceName;
  final String serviceCategory;
  final double servicePrice;
  final String serviceDescription;
  final DateTime? addedAt;

  factory WishlistItem.fromMap(Map<String, dynamic> map) {
    return WishlistItem(
      wishlistId: map['wishlistId'] as String,
      userId: map['userId'] as String,
      serviceId: map['serviceId'] as String,
      serviceName: map['serviceName'] as String,
      serviceCategory: map['serviceCategory'] as String? ?? '',
      servicePrice: (map['servicePrice'] as num?)?.toDouble() ?? 0.0,
      serviceDescription: map['serviceDescription'] as String? ?? '',
      addedAt: _nullableDateTimeFromMap(map['addedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'wishlistId': wishlistId,
      'userId': userId,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'serviceCategory': serviceCategory,
      'servicePrice': servicePrice,
      'serviceDescription': serviceDescription,
      'addedAt': addedAt,
    };
  }
}

class BlogBookmark {
  const BlogBookmark({
    required this.bookmarkId,
    required this.userId,
    required this.articleTitle,
    required this.articleCategory,
    this.savedAt,
  });

  final String bookmarkId;
  final String userId;
  final String articleTitle;
  final String articleCategory;
  final DateTime? savedAt;

  factory BlogBookmark.fromMap(Map<String, dynamic> map) {
    return BlogBookmark(
      bookmarkId: map['bookmarkId'] as String,
      userId: map['userId'] as String,
      articleTitle: map['articleTitle'] as String,
      articleCategory: map['articleCategory'] as String? ?? '',
      savedAt: _nullableDateTimeFromMap(map['savedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookmarkId': bookmarkId,
      'userId': userId,
      'articleTitle': articleTitle,
      'articleCategory': articleCategory,
      'savedAt': savedAt,
    };
  }
}

class SuccessStory {
  const SuccessStory({
    required this.storyId,
    required this.shelterId,
    required this.petName,
    required this.adopterName,
    required this.story,
    this.photoUrl = '',
    this.createdAt,
  });

  final String storyId;
  final String shelterId;
  final String petName;
  final String adopterName;
  final String story;
  final String photoUrl;
  final DateTime? createdAt;

  factory SuccessStory.fromMap(Map<String, dynamic> map) {
    return SuccessStory(
      storyId: map['storyId'] as String,
      shelterId: map['shelterId'] as String,
      petName: map['petName'] as String,
      adopterName: map['adopterName'] as String? ?? '',
      story: map['story'] as String? ?? '',
      photoUrl: map['photoUrl'] as String? ?? '',
      createdAt: _nullableDateTimeFromMap(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'storyId': storyId,
      'shelterId': shelterId,
      'petName': petName,
      'adopterName': adopterName,
      'story': story,
      'photoUrl': photoUrl,
      'createdAt': createdAt,
    };
  }
}

DateTime _dateTimeFromMap(Object? value) {
  if (value is DateTime) {
    return value;
  }
  if (value != null) {
    final dynamic firestoreTimestamp = value;
    final converted = firestoreTimestamp.toDate();
    if (converted is DateTime) {
      return converted;
    }
  }
  return DateTime.now(); // fallback instead of throwing
}

DateTime? _nullableDateTimeFromMap(Object? value) {
  if (value is DateTime) return value;
  if (value != null) {
    final dynamic firestoreTimestamp = value;
    final converted = firestoreTimestamp.toDate();
    if (converted is DateTime) return converted;
  }
  return null;
}
