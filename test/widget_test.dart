import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';


import 'package:lab_practical_2/main.dart'; 

void main() {
  testWidgets('App starts smoke test', (WidgetTester tester) async {
    
    await tester.pumpWidget(MyApp());

    
    expect(find.text('Education Fair Tracker'), findsOneWidget);
  });
}