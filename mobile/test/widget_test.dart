import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heritage/data/datasources/sync_service.dart';
import 'package:heritage/main.dart';

/// Stands in for the real sync, which needs the network and the Isar database.
class _FakeSyncService implements SyncService {
  int calls = 0;

  @override
  Future<void> sync() async => calls++;
}

void main() {
  testWidgets('HeritageApp starts on the splash screen and syncs',
      (WidgetTester tester) async {
    final sync = _FakeSyncService();

    await tester.pumpWidget(ProviderScope(
      overrides: [syncServiceProvider.overrideWithValue(sync)],
      child: const HeritageApp(),
    ));
    await tester.pump();

    expect(find.text('KEBENA'), findsOneWidget);
    expect(sync.calls, 1);

    // Remove the app, then let the splash timers expire. Navigating to the
    // home screen would need the Isar database.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 4));
  });
}
