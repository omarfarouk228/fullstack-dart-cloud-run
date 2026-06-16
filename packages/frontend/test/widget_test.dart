import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/widgets/stats_dashboard.dart';
import 'package:shared_models/shared_models.dart';

void main() {
  testWidgets('renders stats dashboard values', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatsDashboard(
            stats: FeedbackStats(
              totalCount: 3,
              averageRating: 4.2,
              countByCategory: {'bug': 1, 'performance': 2},
            ),
          ),
        ),
      ),
    );

    expect(find.text('3'), findsOneWidget);
    expect(find.text('4.2'), findsOneWidget);
    expect(find.text('Total feedback'), findsOneWidget);
    expect(find.text('Average rating'), findsOneWidget);
  });
}
