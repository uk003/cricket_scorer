import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../domain/entities/innings.dart';

class ManhattanChartWidget extends StatelessWidget {
  final Innings innings;

  const ManhattanChartWidget({super.key, required this.innings});

  @override
  Widget build(BuildContext context) {
    final data = _calculateData(innings);

    return SfCartesianChart(
      primaryXAxis: const NumericAxis(title: AxisTitle(text: 'Overs'), interval: 1),
      primaryYAxis: const NumericAxis(title: AxisTitle(text: 'Runs Scored')),
      title: const ChartTitle(text: 'Runs Per Over (Manhattan)'),
      series: <ColumnSeries<_OverData, double>>[
        ColumnSeries<_OverData, double>(
          dataSource: data,
          xValueMapper: (_OverData data, _) => data.overNum,
          yValueMapper: (_OverData data, _) => data.runs,
          name: 'Runs',
          color: Colors.blueAccent,
          borderRadius: const BorderRadius.all(Radius.circular(4)),
        ),
      ],
    );
  }

  List<_OverData> _calculateData(Innings inn) {
    if (inn.balls.isEmpty) return [];

    List<_OverData> data = [];

    // Reset and redo properly
    int currentOverIndex = 1;
    int ballsInCurrentOver = 0;
    int runsInCurrentOver = 0;

    for (var ball in inn.balls) {
      runsInCurrentOver += ball.totalRuns;

      if (ball.isLegalDelivery) {
        ballsInCurrentOver++;
      }

      if (ballsInCurrentOver == 6) {
        // Over complete
        data.add(
          _OverData(currentOverIndex.toDouble(), runsInCurrentOver.toDouble()),
        );
        currentOverIndex++;
        ballsInCurrentOver = 0;
        runsInCurrentOver = 0;
      }
    }

    // Add partial over
    if (ballsInCurrentOver > 0 || runsInCurrentOver > 0) {
      data.add(
        _OverData(currentOverIndex.toDouble(), runsInCurrentOver.toDouble()),
      );
    }

    return data;
  }
}

class _OverData {
  final double overNum;
  final double runs;

  _OverData(this.overNum, this.runs);
}
