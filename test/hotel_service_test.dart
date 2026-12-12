import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/services/hotel_service.dart';

void main() {
  group('Hotel Service Tests', () {
    late FakeFirebaseFirestore firestore;
    late HotelService hotelService;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      hotelService = HotelService(firestore: firestore);
    });

    test('AC1 - Retrieves hotel documents from Firestore', () async {
      await firestore.collection('hotels').add({
        'name': 'Test Hotel',
        'latitude': 1.46829,
        'longitude': 110.42905,
      });

      final hotels = await hotelService.getHotels();

      expect(hotels, hasLength(1));
      expect(hotels.first.name, 'Test Hotel');
      expect(hotels.first.latitude, 1.46829);
      expect(hotels.first.longitude, 110.42905);
    });

    test('AC2 - Ignores documents without valid coordinates', () async {
      await firestore.collection('hotels').add({
        'name': 'Valid Hotel',
        'latitude': 1.46829,
        'longitude': 110.42905,
      });

      await firestore.collection('hotels').add({
        'name': 'Invalid Hotel',
        'latitude': 'unknown',
        'longitude': 110.42905,
      });

      final hotels = await hotelService.getHotels();

      expect(hotels, hasLength(1));
      expect(hotels.first.name, 'Valid Hotel');
    });

    test('AC3 - Uses a default name when the name is missing', () async {
      await firestore.collection('hotels').add({
        'latitude': 1.46829,
        'longitude': 110.42905,
      });

      final hotels = await hotelService.getHotels();

      expect(hotels, hasLength(1));
      expect(hotels.first.name, 'Unnamed Hotel');
    });

    test('AC4 - Returns an empty list when no hotels exist', () async {
      final hotels = await hotelService.getHotels();

      expect(hotels, isEmpty);
    });
  });
}
