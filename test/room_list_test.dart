import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hotel_reservation_app/room_list_page.dart';

void main() {
  group('Room List Tests', () {
    testWidgets('Displays all three room options', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MaterialApp(home: RoomListPage()));

      expect(find.text('Choose Your Room'), findsOneWidget);
      expect(find.text('Single Room'), findsOneWidget);
      expect(find.text('Double Room'), findsOneWidget);
      expect(find.text('Family Room'), findsOneWidget);
    });

    testWidgets('Expanding room panels displays their descriptions', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MaterialApp(home: RoomListPage()));

      await tester.tap(find.text('Single Room'));
      await tester.pumpAndSettle();

      expect(
        find.text('A room designed for individual stays.'),
        findsOneWidget,
      );

      await tester.ensureVisible(find.text('Double Room'));
      await tester.tap(find.text('Double Room'));
      await tester.pumpAndSettle();

      expect(find.text('A room designed for two guests.'), findsOneWidget);

      await tester.ensureVisible(find.text('Family Room'));
      await tester.tap(find.text('Family Room'));
      await tester.pumpAndSettle();

      expect(find.text('A room designed for family stays.'), findsOneWidget);
    });
  });
}
