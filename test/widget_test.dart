import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:doink_vehicle_scanner/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('DOINK scanner auto-detects without a category selector', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const DoinkApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('DOINK'), findsOneWidget);
    expect(find.text('DOINK SCANNER'), findsOneWidget);
    expect(find.text('VEHICLE'), findsNothing);
    expect(find.text('STRUCTURE'), findsNothing);
    expect(
      find.text(
          'Vehicles: capture the full body. Structures: include the facade.'),
      findsOneWidget,
    );
    expect(
      find.text(
        'DATA NOTICE  ·  Your selected image and Gemini API key are sent directly to Google Gemini for analysis. The key is saved in this app on this device.',
      ),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('DOINK IT'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('DOINK IT'), findsOneWidget);
  });

  testWidgets('settings show About details and GitHub sponsor action', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const DoinkApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('SETUP'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('DOINK  ·  VERSION 1.0.5'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('DOINK  ·  VERSION 1.0.5'), findsOneWidget);
    expect(
      find.text('Independent vehicle and architecture scanner.'),
      findsOneWidget,
    );
    expect(find.text('SPONSOR ON GITHUB'), findsOneWidget);
    expect(
      find.textContaining('provided on a non-commercial basis'),
      findsOneWidget,
    );
    expect(
      find.textContaining('not affiliated with, endorsed by, or sponsored by'),
      findsOneWidget,
    );
    expect(find.text('OPEN PROJECT ON GITHUB'), findsNothing);
  });

  test('legacy saved records remain vehicle records', () {
    final record = ScanRecord.fromJson({
      'id': 'legacy',
      'createdAt': '2025-01-01T00:00:00.000',
      'data': {'make': 'Example', 'model': 'Coupe'},
      'saved': true,
    });

    expect(record.category, ScanCategory.vehicle);
    expect(record.title, 'Example Coupe');
    expect(record.saved, isTrue);
  });

  test('automatic classification accepts only supported scan categories', () {
    expect(ScanCategory.fromDetection('Vehicle'), ScanCategory.vehicle);
    expect(ScanCategory.fromDetection('structure'), ScanCategory.structure);
    expect(ScanCategory.fromDetection('other'), isNull);
  });

  test('structure records retain their category and building title', () {
    final record = ScanRecord.fromJson({
      'id': 'structure',
      'createdAt': '2025-01-01T00:00:00.000',
      'category': 'structure',
      'data': {'building_type': 'Museum'},
    });

    expect(record.category, ScanCategory.structure);
    expect(record.title, 'Museum');
    expect(
        ScanRecord.fromJson(record.toJson()).category, ScanCategory.structure);
  });
}
