import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/hotel_map_page.dart';
import 'package:hotel_reservation_app/services/hotel_service.dart';

class FakeHotelRepository implements HotelRepository {
  FakeHotelRepository({this.hotels = const [], this.shouldFail = false});

  final List<Hotel> hotels;
  final bool shouldFail;

  @override
  Future<List<Hotel>> getHotels() async {
    if (shouldFail) {
      throw Exception('Test repository failure');
    }

    return hotels;
  }
}

class DeniedGeolocatorPlatform extends GeolocatorPlatform {
  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LocationPermission> checkPermission() async {
    return LocationPermission.denied;
  }

  @override
  Future<LocationPermission> requestPermission() async {
    return LocationPermission.denied;
  }
}

Future<void> pumpHotelMap(
  WidgetTester tester, {
  required HotelRepository repository,
}) async {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  dotenv.loadFromString(envString: 'MAPTILER_KEY=');

  await tester.pumpWidget(
    MaterialApp(home: HotelMapPage(hotelService: repository)),
  );

  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  group('Hotel Map Tests', () {
    testWidgets('AC1 - Map page renders its title and controls', (
      tester,
    ) async {
      await pumpHotelMap(tester, repository: FakeHotelRepository());

      expect(find.text('Hotel Map'), findsOneWidget);
      expect(find.byTooltip('Locate me'), findsOneWidget);
      expect(find.byTooltip('Zoom in'), findsOneWidget);
      expect(find.byTooltip('Zoom out'), findsOneWidget);
    });

    testWidgets('AC2 - Hotels are displayed as map markers', (tester) async {
      final repository = FakeHotelRepository(
        hotels: [
          const Hotel(
            id: 'hotel-1',
            name: 'Test Hotel',
            latitude: 1.46829,
            longitude: 110.42905,
          ),
        ],
      );

      await pumpHotelMap(tester, repository: repository);

      expect(find.byTooltip('Test Hotel'), findsOneWidget);
      expect(find.byIcon(Icons.location_on), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('AC3 - Repository failure displays an error message', (
      tester,
    ) async {
      await pumpHotelMap(
        tester,
        repository: FakeHotelRepository(shouldFail: true),
      );

      expect(
        find.text('Unable to load hotels. Please try again.'),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
    testWidgets(
      'AC4 - Denied location permission shows a message and keeps the map available',
      (tester) async {
        final previousPlatform = GeolocatorPlatform.instance;
        GeolocatorPlatform.instance = DeniedGeolocatorPlatform();

        addTearDown(() {
          GeolocatorPlatform.instance = previousPlatform;
        });

        final repository = FakeHotelRepository(
          hotels: [
            const Hotel(
              id: 'hotel-1',
              name: 'Test Hotel',
              latitude: 1.46829,
              longitude: 110.42905,
            ),
          ],
        );

        await pumpHotelMap(tester, repository: repository);

        await tester.tap(find.byTooltip('Locate me'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Location permission denied.'), findsOneWidget);
        expect(find.text('Hotel Map'), findsOneWidget);
        expect(find.byTooltip('Test Hotel'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
