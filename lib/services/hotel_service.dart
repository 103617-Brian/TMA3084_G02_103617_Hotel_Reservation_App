import 'package:cloud_firestore/cloud_firestore.dart';

class Hotel {
  const Hotel({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final double latitude;
  final double longitude;

  factory Hotel.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();

    return Hotel(
      id: document.id,
      name: data['name'] as String? ?? 'Unnamed Hotel',
      latitude: (data['latitude'] as num).toDouble(),
      longitude: (data['longitude'] as num).toDouble(),
    );
  }
}

abstract class HotelRepository {
  Future<List<Hotel>> getHotels();
}

class HotelService implements HotelRepository {
  HotelService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<Hotel>> getHotels() async {
    final snapshot = await _firestore.collection('hotels').get();

    return snapshot.docs
        .where((document) {
          final data = document.data();

          return data['latitude'] is num && data['longitude'] is num;
        })
        .map(Hotel.fromFirestore)
        .toList();
  }
}
