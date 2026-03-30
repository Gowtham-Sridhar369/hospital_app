import 'package:flutter/material.dart';
import '../../../core/services/firestore_service.dart';
import '../../auth/models/user_model.dart';

class DoctorProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<UserModel> _doctors = [];
  bool _isLoading = false;

  List<UserModel> get doctors => _doctors;
  bool get isLoading => _isLoading;

  Future<void> fetchDoctors() async {
    _isLoading = true;
    notifyListeners();

    _doctors = await _firestoreService.getDoctors();

    _isLoading = false;
    notifyListeners();
  }
}