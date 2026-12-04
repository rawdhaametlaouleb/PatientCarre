import 'package:flutter_test/flutter_test.dart';
import 'package:patient_care_app/main.dart';

void main() {
  testWidgets('PatientCare app displays correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const PatientCareApp());

    expect(find.text('PatientCare'), findsOneWidget);
    expect(find.text('Bonjour 👋'), findsOneWidget);
    expect(find.text('Liste des patients'), findsOneWidget);
  });
}

