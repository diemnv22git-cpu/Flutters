import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:note_app_provider/main.dart';

void main() {
  testWidgets('Note App - Thêm và hiển thị ghi chú', (WidgetTester tester) async {
    await tester.pumpWidget(const NoteApp());

    // Kiểm tra ban đầu có chữ "Chưa có ghi chú nào"
    expect(find.textContaining('Chưa có ghi chú nào'), findsOneWidget);

    // Nhấn nút +
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    // Nhập tiêu đề và nội dung
    await tester.enterText(find.widgetWithText(TextField, 'Tiêu đề'), 'Học Flutter');
    await tester.enterText(find.widgetWithText(TextField, 'Bắt đầu viết...'), 'Provider siêu ngon!');
    
    // Nhấn Save
    await tester.tap(find.byIcon(Icons.save));
    await tester.pumpAndSettle();

    // Kiểm tra ghi chú đã xuất hiện
    expect(find.text('Học Flutter'), findsOneWidget);
    expect(find.text('Provider siêu ngon!'), findsOneWidget);
  });
}