import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scheduly/app/core/theme/app_theme.dart';
import 'package:scheduly/app/core/widgets/id_card.dart';
import 'package:scheduly/app/core/widgets/scheduly_chrome.dart';

void main() {
  testWidgets('renders IdCard and FloatingCapsuleDock cleanly', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Column(
            children: [
              const SchedulyBrandBar(),
              const IdCard(
                name: 'Ali Muhammad Firdaus',
                initials: 'AM',
                major: 'Informatika',
                semesterLabel: '5',
                university: 'Universitas Jenderal Soedirman',
                nim: 'H1D024102',
              ),
              FloatingCapsuleDock(
                currentIndex: 0,
                onSelectTab: (_) {},
                onTapAdd: () {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Scheduly'), findsOneWidget);
    expect(find.text('Ali Muhammad Firdaus'), findsOneWidget);
    expect(find.text('Informatika · Semester 5'), findsOneWidget);
  });
}
