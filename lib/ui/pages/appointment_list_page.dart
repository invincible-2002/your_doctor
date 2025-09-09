import 'package:flutter/material.dart';
import '../services/appointments_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AppointmentListPage extends StatelessWidget {
  final String userId; // Current user id
  AppointmentListPage({super.key, required this.userId});

  final AppointmentService _appointmentService = AppointmentService();

  void _showUpdateDialog(BuildContext context, String docId, Map<String, dynamic> data) {
    DateTime selectedDate = DateTime.parse(data['date']);
    TimeOfDay selectedTime = TimeOfDay(
      hour: int.parse(data['time'].split(":")[0]),
      minute: int.parse(data['time'].split(":")[1]),
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Update Appointment"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) selectedDate = picked;
                },
                child: Text("Select Date: ${selectedDate.toString().split(" ")[0]}"),
              ),
              ElevatedButton(
                onPressed: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: selectedTime,
                  );
                  if (picked != null) selectedTime = picked;
                },
                child: Text("Select Time: ${selectedTime.format(context)}"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                // Update firestore
                await _appointmentService.updateAppointment(docId, {
                  "date": "${selectedDate.year}-${selectedDate.month}-${selectedDate.day}",
                  "time": selectedTime.format(context),
                });
                Navigator.pop(context);
              },
              child: const Text("Update"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Appointments")),
      body: StreamBuilder<QuerySnapshot>(
        stream: _appointmentService.getAppointments(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No appointments yet"));
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(data['doctorName'] ?? 'No Name'),
                  subtitle: Text("${data['specialist'] ?? ''}\n${data['date'] ?? ''} ${data['time'] ?? ''}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Update button
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.orange),
                        onPressed: () => _showUpdateDialog(context, doc.id, data),
                      ),
                      // Delete button
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await _appointmentService.deleteAppointment(doc.id);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
