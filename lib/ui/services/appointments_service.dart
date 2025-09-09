import 'package:cloud_firestore/cloud_firestore.dart';

class AppointmentService {
  final CollectionReference _appointments =
  FirebaseFirestore.instance.collection('appointments');

  // Create
  Future<void> addAppointment({
    required String doctorName,
    required String specialist,
    required String userId,
    required String date,
    required String time,
    required String status,
  }) async {
    await _appointments.add({
      "doctorName": doctorName,
      "specialist": specialist,
      "userId": userId,
      "date": date,
      "time": time,
      "status": status,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  // Read (all appointments for a user)
  Stream<QuerySnapshot> getAppointments(String userId) {
    return _appointments.where("userId", isEqualTo: userId).snapshots();
  }

  // Update appointment
  Future<void> updateAppointment(String id, Map<String, dynamic> data) async {
    await _appointments.doc(id).update(data);
  }

  // Delete appointment
  Future<void> deleteAppointment(String id) async {
    await _appointments.doc(id).delete();
  }
}
