import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/appointment_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ================= USERS =================

  Future<void> saveUser(UserModel user) async {
    await _db.collection('users').doc(user.uid).set({
    'uid': user.uid,
    'name': user.name,
    'email': user.email,
    'role': user.role,
  });
  }

  Future<UserModel?> getUser(String uid) async {
    DocumentSnapshot doc = await _db.collection('users').doc(uid).get();

    if (doc.exists) {
      return UserModel.fromMap(doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  Future<List<UserModel>> getDoctors() async {
  try {
    final snapshot = await _db
        .collection('users')
        .where('role', isEqualTo: 'doctor')
        .get();

    return snapshot.docs
        .map((doc) => UserModel.fromMap(doc.data()))
        .toList();
  } catch (e) {
    print("Error fetching doctors: $e");
    return [];
  }
}

  Future<void> updateUser(UserModel user) async {
    await _db.collection('users').doc(user.uid).update(user.toMap());
  }

  // ================= APPOINTMENTS =================

  // 🔹 CREATE APPOINTMENT
  Future<String?> createAppointment(AppointmentModel appointment) async {
    try {
      await _db
          .collection('appointments')
          .doc(appointment.id)
          .set(appointment.toMap());

      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // 🔹 GET APPOINTMENTS (PATIENT - FUTURE)
  Future<List<AppointmentModel>> getAppointmentsByPatient(
      String patientId) async {
    final snapshot = await _db
        .collection('appointments')
        .where('patientId', isEqualTo: patientId)
        .get();

    return snapshot.docs
        .map((doc) =>
            AppointmentModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  // 🔹 STREAM APPOINTMENTS (PATIENT - REALTIME)
  Stream<List<AppointmentModel>> streamAppointmentsByPatient(
      String patientId) {
    return _db
        .collection('appointments')
        .where('patientId', isEqualTo: patientId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) =>
              AppointmentModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // 🔹 GET BOOKED SLOTS (FOR TIME SLOT FEATURE)
  Stream<List<String>> getBookedSlots({
    required String doctorId,
    required String date,
  }) {
    return _db
        .collection('appointments')
        .where('doctorId', isEqualTo: doctorId)   
        .where('date', isEqualTo: date)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => doc['timeSlot'] as String)
          .toList();
    });
  }

  // 🔹 GET APPOINTMENTS (DOCTOR)
  Future<List<AppointmentModel>> getAppointmentsByDoctor(
      String doctorId) async {
    final snapshot = await _db
        .collection('appointments')
        .where('doctorId', isEqualTo: doctorId)
        .get();

    return snapshot.docs
        .map((doc) =>
            AppointmentModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  // 🔹 UPDATE STATUS (APPROVE / REJECT)
  Future<void> updateAppointmentStatus(
      String id, String status) async {
    await _db
        .collection('appointments')
        .doc(id)
        .update({'status': status});
  }

  Future<bool> isSlotAvailable({
    required String doctorId,
    required String date,
    required String timeSlot,
  }) async {
    final snapshot = await _db
        .collection('appointments')
        .where('doctorId', isEqualTo: doctorId)
        .where('date', isEqualTo: date)
        .where('timeSlot', isEqualTo: timeSlot)
        .where('status', whereIn: ['pending', 'approved'])
        .get();

    return snapshot.docs.isEmpty;
  }

  // 🔹 DELETE APPOINTMENT (CANCEL)
  Future<void> deleteAppointment(String id) async {
    await _db.collection('appointments').doc(id).delete();
  }
}
