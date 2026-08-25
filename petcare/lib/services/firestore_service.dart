import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/pawfectcare_models.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get users =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get pets =>
      _firestore.collection('pets');

  CollectionReference<Map<String, dynamic>> get appointments =>
      _firestore.collection('appointments');

  CollectionReference<Map<String, dynamic>> get medicalRecords =>
      _firestore.collection('medicalRecords');

  CollectionReference<Map<String, dynamic>> get shelterListings =>
      _firestore.collection('shelterListings');

  Future<void> saveUser(User user) => users.doc(user.uid).set(user.toMap());

  Future<void> savePet(Pet pet) => pets.doc(pet.petId).set(pet.toMap());

  Future<void> saveAppointment(Appointment appointment) =>
      appointments.doc(appointment.appId).set(appointment.toMap());

  Future<void> saveMedicalRecord(MedicalRecord record) =>
      medicalRecords.doc(record.recordId).set(record.toMap());

  Future<void> saveShelterListing(ShelterListing listing) =>
      shelterListings.doc(listing.listingId).set(listing.toMap());

  Stream<List<User>> watchUsers() => users.snapshots().map(
    (snapshot) =>
        snapshot.docs.map((document) => User.fromMap(document.data())).toList(),
  );

  Stream<List<Pet>> watchPets() => pets.snapshots().map(
    (snapshot) =>
        snapshot.docs.map((document) => Pet.fromMap(document.data())).toList(),
  );

  Stream<List<Appointment>> watchAppointments() => appointments.snapshots().map(
    (snapshot) => snapshot.docs
        .map((document) => Appointment.fromMap(document.data()))
        .toList(),
  );

  Stream<List<MedicalRecord>> watchMedicalRecords() =>
      medicalRecords.snapshots().map(
        (snapshot) => snapshot.docs
            .map((document) => MedicalRecord.fromMap(document.data()))
            .toList(),
      );

  Stream<List<ShelterListing>> watchShelterListings() =>
      shelterListings.snapshots().map(
        (snapshot) => snapshot.docs
            .map((document) => ShelterListing.fromMap(document.data()))
            .toList(),
      );
}
