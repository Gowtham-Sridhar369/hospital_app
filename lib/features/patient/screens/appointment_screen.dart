import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/services/firestore_service.dart';
import '../../../core/models/appointment_model.dart';
import '../../auth/providers/auth_provider.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  // 🔹 STATUS COLOR
  Color _getStatusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    // ✅ NULL SAFETY FIX
    if (user == null) {
      return const Center(child: Text("User not logged in"));
    }

    return StreamBuilder<List<AppointmentModel>>(
      stream:
          FirestoreService().streamAppointmentsByPatient(user.uid),

      builder: (context, snapshot) {
        // 🔹 LOADING
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: Text("Loading..."));
        }

        // 🔹 ERROR
        if (snapshot.hasError) {
          return const Center(child: Text("Something went wrong"));
        }

        final appointments = snapshot.data ?? [];

        // 🔹 EMPTY STATE
        if (appointments.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.calendar_today,
                    size: 50, color: Colors.grey),
                SizedBox(height: 10),
                Text("No appointments yet"),
              ],
            ),
          );
        }

        // 🔹 LIST
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: appointments.length,
          itemBuilder: (context, index) {
            final appt = appointments[index];

            return Dismissible(
              key: Key(appt.id),
              direction: DismissDirection.endToStart,

              // 🔴 RED BACKGROUND
              background: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20),
                alignment: Alignment.centerRight,
                color: Colors.red,
                child: const Icon(Icons.delete,
                    color: Colors.white),
              ),

              // 🔥 CONFIRM DIALOG
              confirmDismiss: (direction) async {
                return await showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title:
                        const Text("Cancel Appointment"),
                    content: const Text(
                        "Are you sure you want to cancel?"),
                    actions: [
                      TextButton(
                        onPressed: () =>
                            Navigator.pop(context, false),
                        child: const Text("No"),
                      ),
                      TextButton(
                        onPressed: () =>
                            Navigator.pop(context, true),
                        child: const Text("Yes"),
                      ),
                    ],
                  ),
                );
              },

              // 🔥 DELETE ACTION
              onDismissed: (direction) async {
                await FirestoreService()
                    .deleteAppointment(appt.id);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content:
                          Text("Appointment Cancelled")),
                );
              },

              // 🔹 CARD UI
              child: Card(
                margin:
                    const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.local_hospital,
                    color: Colors.blue,
                  ),
                  title: Text(
                    appt.doctorName,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 5),
                      Text("📅 Date: ${appt.date}"),
                      Text("⏰ Time: ${appt.timeSlot}"),
                      const SizedBox(height: 5),
                      Text(
                        appt.status.toUpperCase(),
                        style: TextStyle(
                          color:
                              _getStatusColor(appt.status),
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}