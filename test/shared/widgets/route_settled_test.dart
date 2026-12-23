import 'package:flutter/material.dart';
import 'package:flutter_template/shared/widgets/route_settled.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('content waits for the route to stop moving', (tester) async {
    final key = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(navigatorKey: key, home: const Text('home')),
    );
    key.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const RouteSettled(
          placeholder: Text('placeholder'),
          child: Text('content'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('content'), findsNothing);
    expect(find.text('placeholder'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('content'), findsOneWidget);
    expect(find.text('placeholder'), findsNothing);
  });

  testWidgets('with no route animation, the content shows at once',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RouteSettled(
          placeholder: Text('placeholder'),
          child: Text('content'),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('content'), findsOneWidget);
  });
}
