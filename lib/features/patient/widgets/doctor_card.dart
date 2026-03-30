import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../auth/models/user_model.dart';

class DoctorCard extends StatelessWidget {
  final UserModel doctor;

  const DoctorCard({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(doctor.name[0].toUpperCase()),
        ),
        title: Text(doctor.name),
        subtitle: Text(doctor.email),
        trailing: ElevatedButton(
          onPressed: () {
            context.push('/book-appointment', extra: doctor);
          },
          child: const Text("Book"),
        ),
      ),
    );
  }
}