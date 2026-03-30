import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/doctor_provider.dart';
import '../widgets/doctor_card.dart';

class PatientDashboard extends StatefulWidget {
  const PatientDashboard({super.key});

  @override
  State<PatientDashboard> createState() => _PatientDashboardState();
}

class _PatientDashboardState extends State<PatientDashboard> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<DoctorProvider>().fetchDoctors();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DoctorProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text("Doctors")),

      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.doctors.isEmpty
              ? const Center(child: Text("No doctors available"))
              : ListView.builder(
                  itemCount: provider.doctors.length,
                  itemBuilder: (context, index) {
                    return DoctorCard(
                      doctor: provider.doctors[index],
                    );
                  },
                ),
    );
  }
}