import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:news_reader_app/main.dart'; // tên folder của bạn

void main() {
  testWidgets('NewsApp hiển thị danh sách tin tức', (WidgetTester tester) async {
    // Build app của chúng ta
    await tester.pumpWidget(const NewsApp());

    // Ban đầu phải có CircularProgressIndicator (đang loading)
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Đợi API trả về (giả lập hoàn thành Future)
    await tester.pumpAndSettle();

    // Sau khi load xong phải có ít nhất 1 Card hoặc text tiêu đề
    expect(find.byType(Card), findsWidgets);
    // Hoặc kiểm tra có chữ "Tin tức mới nhất" trong AppBar
    expect(find.text('Tin tức mới nhất'), findsOneWidget);
  });
}