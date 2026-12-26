import 'package:flutter_test/flutter_test.dart';
import 'package:afnan_software/main.dart';

void main() {
  testWidgets('Afnan Software app starts', (tester) async {
    await tester.pumpWidget(const AfnanApp());
    expect(find.text('AFNAN SOFTWARE'), findsOneWidget);
    expect(find.text('Business Overview'), findsOneWidget);
  });
}
