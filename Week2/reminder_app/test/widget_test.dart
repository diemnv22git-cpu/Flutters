import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reminder_app/main.dart';

void main() {
  testWidgets('Reminder App khởi động thành công', (WidgetTester tester) async {
    await tester.pumpWidget(const ReminderApp());
    expect(find.text('Nhắc Việc Của Tôi'), findsOneWidget);
    expect(find.byIcon(Icons.add_alarm), findsOneWidget);
  });
}