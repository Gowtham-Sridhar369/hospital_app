import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../../../core/models/user_model.dart';
import '../../../core/models/appointment_model.dart';
import '../../../core/services/firestore_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/utils/time_slots.dart';
import '../providers/slot_provider.dart';

class BookAppointmentScreen extends StatefulWidget {
  final UserModel doctor;

  const BookAppointmentScreen({
    super.key,
    required this.doctor,
  });

  @override
  State<BookAppointmentScreen> createState() =>
      _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  DateTime? selectedDate;
  String? selectedTimeSlot;

  final FirestoreService _firestore = FirestoreService();

  // 📅 PICK DATE
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      initialDate: DateTime.now(),
    );

    if (picked != null) {
      final formattedDate = picked.toIso8601String().split('T')[0];

      setState(() {
        selectedDate = picked;
        selectedTimeSlot = null;
      });

      // Load booked slots
      context.read<SlotProvider>().listenSlots(
        widget.doctor.uid,
        formattedDate,
      );
    }
  }

  // 📌 BOOK APPOINTMENT
  Future<void> _bookAppointment() async {
    if (selectedDate == null || selectedTimeSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Select date & time")),
      );
      return;
    }

    final user = context.read<AuthProvider>().user;

    if (user == null) return;

    final appointment = AppointmentModel(
      id: const Uuid().v4(),
      patientId: user.uid,
      doctorId: widget.doctor.uid,
      doctorName: widget.doctor.name,
      patientName: user.name,
      date: selectedDate!.toIso8601String().split('T')[0],
      timeSlot: selectedTimeSlot!,
      status: 'pending',
      createdAt: Timestamp.now(),
    );

    final error = await _firestore.createAppointment(appointment);

    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Appointment Booked")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final slotProvider = context.watch<SlotProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text("Book with ${widget.doctor.name}"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: _pickDate,
              child: const Text("Select Date"),
            ),

            const SizedBox(height: 20),

            if (selectedDate != null)
              Text(
                "Date: ${selectedDate!.toIso8601String().split('T')[0]}",
              ),

            const SizedBox(height: 20),

            if (selectedDate != null)
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: TimeSlots.slots.map((slot) {
                  final isSelected = selectedTimeSlot == slot;
                  final isBooked = slotProvider.isSlotBooked(slot);

                  return GestureDetector(
                    onTap: isBooked
                        ? null
                        : () {
                            setState(() {
                              selectedTimeSlot = slot;
                            });
                          },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isBooked
                            ? Colors.grey
                            : isSelected
                                ? Colors.blue
                                : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        slot,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _bookAppointment,
              child: const Text("Confirm Booking"),
            ),
          ],
        ),
      ),
    );
  }
}