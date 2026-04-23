import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rio_baldosas/main.dart';
import 'package:rio_baldosas/screens/home_screen.dart';

void main() {
  testWidgets('Rio Baldosas app test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Verifica que la app inicia correctamente
    expect(find.byType(MaterialApp), findsOneWidget);
    
    // Verifica que el HomeScreen está presente
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
