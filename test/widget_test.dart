import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';

import 'package:flutter_application_1/src/app.dart';
import 'package:flutter_application_1/src/bootstrap/app_bootstrap.dart';

void main() {
  testWidgets('owner can request a driver and driver can accept the trip', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const OwnerDriverApp(
        bootstrap: AppBootstrapResult(
          mode: RealtimeBootstrapMode.demo,
          headline: 'Demo mode is active',
          detail: 'Firebase is not configured in this widget test.',
          setupSteps: ['Run flutterfire configure'],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('DriveMate'), findsOneWidget);
    expect(find.text('Keep more than one car on standby.'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('owner-request-button')));
    await tester.tap(find.byKey(const Key('owner-request-button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Request broadcast'), findsOneWidget);

    await tester.tap(find.byKey(const Key('role-driver')));
    await tester.pumpAndSettle();

    expect(
      find.text('A nearby owner is waiting for a driver.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byKey(const Key('driver-accept-button')));
    await tester.tap(find.byKey(const Key('driver-accept-button')));
    await tester.pumpAndSettle();

    expect(find.text('Driver On The Way'), findsWidgets);
  });
}
