import 'package:flutter/material.dart';

import '../../../core/models/user_model.dart';
import '../../../core/services/firestore_service.dart';
import 'appointment_screen.dart';
import 'book_appointment_screen.dart';

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  final FirestoreService _firestore = FirestoreService();
  List<UserModel> doctors = [];

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    final data = await _firestore.getDoctors();
    setState(() {
      doctors = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (doctors.isEmpty) {
      return const Center(child: Text("No doctors available"));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: doctors.length,
      itemBuilder: (context, index) {
        final doc = doctors[index];

        return Card(
          child: ListTile(
            title: Text(doc.name),
            subtitle: Text(doc.email),
            trailing: ElevatedButton(
              child: const Text("Book"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BookAppointmentScreen(doctor: doc),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
