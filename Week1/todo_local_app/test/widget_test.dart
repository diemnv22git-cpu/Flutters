import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:todo_local_app/main.dart'; // tên folder project của bạn

void main() {
  testWidgets('TodoApp có tiêu đề và thêm được task', (WidgetTester tester) async {
    // Build app và kích hoạt frame đầu tiên
    await tester.pumpWidget(const TodoApp());

    // Kiểm tra có chữ "My Todo List" không
    expect(find.text('My Todo List'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);

    // Nhập và thêm một task
    await tester.enterText(find.byType(TextField), 'Học Flutter');
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump(); // rebuild lại UI

    // Kiểm tra task đã xuất hiện chưa
    expect(find.text('Học Flutter'), findsOneWidget);
  });
}