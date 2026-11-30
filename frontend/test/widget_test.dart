// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';
import 'package:frontend/core/api_client.dart';
import 'package:frontend/core/app_state.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Dashboard renders the main navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(ApiClient()),
        child: const SahabatMasjidApp(),
      ),
    );

    expect(find.text('Ringkasan'), findsWidgets);
    expect(find.text('Ringkasan Masjid'), findsOneWidget);
    expect(find.text('Transaksi Terbaru'), findsOneWidget);
  });

  testWidgets('Activity date field opens a date picker', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(ApiClient()),
        child: const SahabatMasjidApp(),
      ),
    );

    await tester.tap(find.byIcon(Icons.calendar_month_rounded).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah Kegiatan'));
    await tester.pumpAndSettle();

    final dateField = tester.widget<TextField>(
      find.byKey(const Key('activity-date-picker')),
    );
    expect(dateField.readOnly, isTrue);

    await tester.tap(find.byKey(const Key('activity-date-picker')));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarDatePicker), findsOneWidget);
  });

  testWidgets('Donation donor is optional and amount accepts digits only', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(ApiClient()),
        child: const SahabatMasjidApp(),
      ),
    );

    await tester.tap(find.byIcon(Icons.volunteer_activism_rounded).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Catat Donasi'));
    await tester.pumpAndSettle();

    expect(find.text('Nama donatur (opsional)'), findsOneWidget);
    final amountField = find.byKey(const Key('donation-amount-input'));
    await tester.enterText(amountField, '12abc.50');
    expect(
      tester
          .widget<EditableText>(
            find.descendant(
              of: amountField,
              matching: find.byType(EditableText),
            ),
          )
          .controller
          .text,
      '1250',
    );
  });
}
