import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weather_app_clean/main.dart';

void main() {
  testWidgets('Weather App hiển thị loading ban đầu', (WidgetTester tester) async {
    await tester.pumpWidget(const WeatherApp());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}