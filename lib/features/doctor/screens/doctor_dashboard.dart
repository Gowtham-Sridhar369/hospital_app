import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/appointment_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/services/firestore_service.dart';
import '../../auth/providers/auth_provider.dart';

class DoctorDashboard extends StatefulWidget {
  const DoctorDashboard({super.key});

  @override
  State<DoctorDashboard> createState() => _DoctorDashboardState();
}

class _DoctorDashboardState extends State<DoctorDashboard> {
  final FirestoreService _firestore = FirestoreService();

  List<AppointmentModel> appointments = [];
  Map<String, UserModel> patientMap = {};

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  // ✅ Format date (yyyy-mm-dd → dd/mm/yyyy)
  String formatDate(String date) {
    try {
      final parts = date.split('-');
      return "${parts[2]}/${parts[1]}/${parts[0]}";
    } catch (e) {
      return date; // fallback
    }
  }

  Future<void> _loadAppointments() async {
    final doctor = context.read<AuthProvider>().user;

    try {
      final fetchedAppointments = await _firestore.getAppointmentsByDoctor(
        doctor!.uid,
      );

      // Fetch patient details
      for (var appt in fetchedAppointments) {
        if (!patientMap.containsKey(appt.patientId)) {
          final user = await _firestore.getUser(appt.patientId);
          if (user != null) {
            patientMap[appt.patientId] = user;
          }
        }
      }

      setState(() {
        appointments = fetchedAppointments;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error loading appointments: $e")),
        );
      }
    }
  }

  Future<void> _updateStatus(String id, String status) async {
    try {
      await _firestore.updateAppointmentStatus(id, status);
      await _loadAppointments();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Status updated to $status")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error updating status: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final doctor = context.read<AuthProvider>().user;

    return Scaffold(
      appBar: AppBar(
        title: Text("Dr. ${doctor?.name ?? ''}"),
        actions: [
          IconButton(
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: appointments.isEmpty
          ? const Center(child: Text("No Appointments Available"))
          : RefreshIndicator(
              onRefresh: _loadAppointments,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: appointments.length,
                itemBuilder: (context, index) {
                  final appt = appointments[index];
                  final patient = patientMap[appt.patientId];

                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            patient?.name ?? "Patient",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),

                          Text(patient?.email ?? ""),
                          const SizedBox(height: 6),

                          // ✅ FIXED DATE + TIME DISPLAY
                          Text(
                            "${formatDate(appt.date)} • ${appt.timeSlot}",
                            style: Theme.of(context).textTheme.bodySmall,
                          ),

                          const SizedBox(height: 6),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Status: ${appt.status}"),
                              if (appt.status == 'pending')
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.check,
                                        color: Colors.green,
                                      ),
                                      onPressed: () =>
                                          _updateStatus(appt.id, 'approved'),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.close,
                                        color: Colors.red,
                                      ),
                                      onPressed: () =>
                                          _updateStatus(appt.id, 'rejected'),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}