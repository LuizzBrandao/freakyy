import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:freak/main.dart';

void main() {
  testWidgets('App carrega a tela inicial com os nichos', (WidgetTester tester) async {
    await tester.pumpWidget(const FreakApp());

    expect(find.text('Freak'), findsOneWidget);
    expect(find.text('Peito'), findsOneWidget);
    expect(find.text('Pernas'), findsOneWidget);

    expect(find.byIcon(Icons.fitness_center), findsWidgets);
    expect(find.byIcon(Icons.show_chart), findsOneWidget);
  });
}
