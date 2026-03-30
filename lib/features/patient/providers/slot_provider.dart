import 'package:flutter/material.dart';
import '../../../core/services/firestore_service.dart';

class SlotProvider extends ChangeNotifier {
  final FirestoreService _firestore = FirestoreService();

  List<String> bookedSlots = [];
  bool isLoading = false;

  void listenSlots(String doctorId, String date) {
    isLoading = true;
    notifyListeners();

    _firestore.getBookedSlots(doctorId: doctorId, date: date).listen((slots) {
      bookedSlots = slots;
      notifyListeners();
    });
  }

  bool isSlotBooked(String slot) {
    return bookedSlots.contains(slot);
  }
}