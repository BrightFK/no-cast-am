import 'package:flutter_test/flutter_test.dart';
import 'package:no_cast_am/app/app.dart';

void main() {
  testWidgets('NoCastAm homepage loads', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('NoCastAm'), findsWidgets);
  });
}
