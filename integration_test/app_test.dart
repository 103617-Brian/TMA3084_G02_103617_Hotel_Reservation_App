import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';
import 'package:hotel_reservation_app/services/hotel_service.dart';
import 'package:hotel_reservation_app/services/reservation_service.dart';

class FakeReservationWriter implements ReservationWriter {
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
    return 'integration-test-reservation';
  }
}

class FakeHotelRepository implements HotelRepository {
  @override
  Future<List<Hotel>> getHotels() async {
    return [
      const Hotel(
        id: 'test-hotel',
        name: 'Integration Test Hotel',
        latitude: 1.46829,
        longitude: 110.42905,
      ),
    ];
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Booking page navigates to hotel map', (tester) async {
    dotenv.loadFromString(envString: 'MAPTILER_KEY=');
    await tester.pumpWidget(
      MaterialApp(
        home: BookingFormPage(
          reservationWriter: FakeReservationWriter(),
          userId: 'integration-test-user',
          hotelRepository: FakeHotelRepository(),
        ),
      ),
    );

    expect(find.text('Hotel Reservation'), findsOneWidget);

    await tester.tap(find.byTooltip('View hotel map'));
    await tester.pumpAndSettle();

    expect(find.text('Hotel Map'), findsOneWidget);
    expect(find.byTooltip('Locate me'), findsOneWidget);
  });
}
