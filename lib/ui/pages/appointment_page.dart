import 'package:flutter/material.dart';
import '../services/appointments_service.dart';

class AppointmentPage extends StatefulWidget {
  final String doctorName;
  final String specialist;

  const AppointmentPage({
    super.key,
    required this.doctorName,
    required this.specialist,
  });

  @override
  State<AppointmentPage> createState() => _AppointmentPageState();
}

class _AppointmentPageState extends State<AppointmentPage> {
  final AppointmentService _appointmentService = AppointmentService();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _confirmAppointment() async {
    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select date & time")),
      );
      return;
    }

    final date = "${_selectedDate!.year}-${_selectedDate!.month}-${_selectedDate!.day}";
    final time = _selectedTime!.format(context);

    await _appointmentService.addAppointment(
      doctorName: widget.doctorName,
      specialist: widget.specialist,
      userId: "testUser123", // later FirebaseAuth user.uid
      date: date,
      time: time,
      status: "pending",
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Appointment booked!")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Book Appointment")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Doctor: ${widget.doctorName}",
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text("Specialist: ${widget.specialist}"),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _pickDate,
              child: Text(_selectedDate == null
                  ? "Select Date"
                  : _selectedDate.toString().split(" ")[0]),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _pickTime,
              child: Text(_selectedTime == null
                  ? "Select Time"
                  : _selectedTime!.format(context)),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _confirmAppointment,
              child: const Text("Confirm Appointment"),
            ),
          ],
        ),
      ),
    );
  }
}
