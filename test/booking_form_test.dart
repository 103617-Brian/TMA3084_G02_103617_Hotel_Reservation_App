import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hotel_reservation_app/services/reservation_service.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';

class FakeReservationWriter implements ReservationWriter {
  bool wasCalled = false;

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
    wasCalled = true;
    return 'test-reservation-id';
  }
}

Future<void> pumpBookingForm(
  WidgetTester tester, {
  FakeReservationWriter? writer,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      home: BookingFormPage(
        reservationWriter: writer ?? FakeReservationWriter(),
        userId: 'test-user-123',
      ),
    ),
  );
}

void main() {
  group('Booking Form Tests', () {
    testWidgets('AC1 - Empty submission displays all required errors', (
      tester,
    ) async {
      await pumpBookingForm(tester);

      await tester.tap(find.text('Reserve'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter your name'), findsOneWidget);
      expect(find.text('Please enter your phone number'), findsOneWidget);
      expect(find.text('Choose a check-in date'), findsOneWidget);
      expect(find.text('Please accept the hotel policy'), findsOneWidget);
    });

    testWidgets('AC2 - Phone number with fewer than 10 digits is rejected', (
      tester,
    ) async {
      await pumpBookingForm(tester);

      await tester.enterText(find.byType(TextFormField).at(0), 'Ali Hassan');
      await tester.enterText(find.byType(TextFormField).at(1), '012345678');

      await tester.tap(find.text('Reserve'));
      await tester.pumpAndSettle();

      expect(find.text('Use 10 or 11 digits, numbers only'), findsOneWidget);
    });

    testWidgets('AC3 - Name with fewer than 3 characters is rejected', (
      tester,
    ) async {
      await pumpBookingForm(tester);

      await tester.enterText(find.byType(TextFormField).at(0), 'Al');
      await tester.enterText(find.byType(TextFormField).at(1), '0123456789');

      await tester.tap(find.text('Reserve'));
      await tester.pumpAndSettle();

      expect(find.text('Name must have at least 3 characters'), findsOneWidget);
    });

    testWidgets('AC4 - Valid details navigate to Choose Your Room', (
      tester,
    ) async {
      final writer = FakeReservationWriter();
      await pumpBookingForm(tester, writer: writer);

      await tester.enterText(find.byType(TextFormField).at(0), 'Ali Hassan');
      await tester.enterText(find.byType(TextFormField).at(1), '0123456789');

      await tester.tap(find.text('Choose check-in date'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('I accept the hotel policy'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reserve'));
      await tester.pumpAndSettle();

      expect(find.text('Choose Your Room'), findsOneWidget);
      expect(find.text('Single Room'), findsOneWidget);
      expect(find.text('Double Room'), findsOneWidget);
      expect(find.text('Family Room'), findsOneWidget);
      expect(writer.wasCalled, isTrue);
    });

    testWidgets('AC5 - Name error disappears after valid name is entered', (
      tester,
    ) async {
      await pumpBookingForm(tester);

      await tester.tap(find.text('Reserve'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter your name'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Ali Hassan');
      await tester.pumpAndSettle();

      expect(find.text('Please enter your name'), findsNothing);
    });
  });
}
