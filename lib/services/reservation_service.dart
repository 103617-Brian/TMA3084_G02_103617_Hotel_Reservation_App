import 'package:cloud_firestore/cloud_firestore.dart';

abstract interface class ReservationWriter {
  Future<String> createReservation({
    required String userId,
    required String guestName,
    required String phone,
    required DateTime checkInDate,
    required int guests,
    required String roomType,
    required bool breakfast,
    required bool policyAccepted,
  });
}

class ReservationService implements ReservationWriter {
  ReservationService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<String> createReservation({
    required String userId,
    required String guestName,
    required String phone,
    required DateTime checkInDate,
    required int guests,
    required String roomType,
    required bool breakfast,
    required bool policyAccepted,
  }) async {
    final document = await _firestore.collection('reservations').add({
      'userId': userId,
      'guestName': guestName,
      'phone': phone,
      'checkInDate': Timestamp.fromDate(checkInDate),
      'guests': guests,
      'roomType': roomType,
      'breakfast': breakfast,
      'policyAccepted': policyAccepted,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return document.id;
  }
}
