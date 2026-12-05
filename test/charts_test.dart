import 'package:ahdafi/app/localization/l10n.dart';
import 'package:ahdafi/core/theme/app_theme.dart';
import 'package:ahdafi/shared/widgets/charts/bar_chart.dart';
import 'package:ahdafi/shared/widgets/charts/donut_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    theme: AppTheme.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: Center(child: SizedBox(width: 320, child: child))),
  );
}

void main() {
  group('BarChart', () {
    testWidgets('shows a label for every bar and a value for non-zero bars',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const BarChart(
            entries: [
              BarChartEntry(label: 'Mon', value: 3),
              BarChartEntry(label: 'Tue', value: 0),
              BarChartEntry(label: 'Wed', value: 7),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mon'), findsOneWidget);
      expect(find.text('Tue'), findsOneWidget);
      expect(find.text('Wed'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      expect(find.text('0'), findsNothing); // Zero is a baseline, not a label.
    });

    testWidgets('handles an all-zero chart', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const BarChart(
            entries: [
              BarChartEntry(label: 'A', value: 0),
              BarChartEntry(label: 'B', value: 0),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('A'), findsOneWidget);
    });

    testWidgets('handles an empty list', (tester) async {
      await tester.pumpWidget(_wrap(const BarChart(entries: [])));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('the first bar follows the reading direction',
        (tester) async {
      const entries = [
        BarChartEntry(label: 'first', value: 1),
        BarChartEntry(label: 'last', value: 2),
      ];

      await tester.pumpWidget(_wrap(const BarChart(entries: entries)));
      await tester.pumpAndSettle();
      final leftToRight = tester.getCenter(find.text('first')).dx <
          tester.getCenter(find.text('last')).dx;
      expect(leftToRight, isTrue);

      await tester.pumpWidget(
        _wrap(const BarChart(entries: entries), locale: const Locale('ar')),
      );
      await tester.pumpAndSettle();
      final rightToLeft = tester.getCenter(find.text('first')).dx >
          tester.getCenter(find.text('last')).dx;
      expect(rightToLeft, isTrue);
    });

    testWidgets('does not overflow with a large font scale', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _wrap(
            const BarChart(
              entries: [
                BarChartEntry(label: 'Mon 8', value: 12),
                BarChartEntry(label: 'Tue 9', value: 3),
                BarChartEntry(label: 'Wed 10', value: 0),
                BarChartEntry(label: 'Thu 11', value: 5),
                BarChartEntry(label: 'Fri 12', value: 1),
                BarChartEntry(label: 'Sat 13', value: 2),
                BarChartEntry(label: 'Sun 14', value: 8),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('DonutChart', () {
    testWidgets('draws slices and shows the centre widget', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const DonutChart(
            segments: [
              DonutSegment(value: 2, color: Colors.green),
              DonutSegment(value: 1, color: Colors.orange),
            ],
            center: Text('3'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('3'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(DonutChart),
          matching: find.byType(CustomPaint),
        ),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('an empty dataset shows an empty ring without errors',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const DonutChart(
            segments: [
              DonutSegment(value: 0, color: Colors.green),
              DonutSegment(value: 0, color: Colors.orange),
            ],
            center: Text('0'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('0'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a single slice fills the ring', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const DonutChart(
            segments: [DonutSegment(value: 5, color: Colors.green)],
            center: Text('5'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
