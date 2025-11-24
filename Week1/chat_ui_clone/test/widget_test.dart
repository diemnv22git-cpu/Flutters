import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chat_ui_clone/main.dart'; // tên folder project của bạn

void main() {
  testWidgets('Chat UI hiển thị đúng', (WidgetTester tester) async {
    // Build app của chúng ta
    await tester.pumpWidget(const ChatApp());

    // Kiểm tra có AppBar với tên "Anna"
    expect(find.text('Anna'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byIcon(Icons.send), findsOneWidget);

    // Gõ và gửi 1 tin nhắn
    await tester.enterText(find.byType(TextField), 'Hello Flutter!');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pump();

    // Kiểm tra tin nhắn đã xuất hiện
    expect(find.text('Hello Flutter!'), findsOneWidget);
  });
}