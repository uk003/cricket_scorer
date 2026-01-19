import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../domain/entities/innings.dart';
import '../../domain/entities/ball.dart';

class RunRateGraphWidget extends StatelessWidget {
  final Innings innings;

  const RunRateGraphWidget({super.key, required this.innings});

  @override
  Widget build(BuildContext context) {
    final data = _calculateRunRateData(innings);

    return SfCartesianChart(
      primaryXAxis: const NumericAxis(title: AxisTitle(text: 'Overs'), interval: 1),
      primaryYAxis: const NumericAxis(title: AxisTitle(text: 'Runs')),
      title: const ChartTitle(text: 'Run Progression'),
      series: <LineSeries<_RunData, double>>[
        LineSeries<_RunData, double>(
          dataSource: data,
          xValueMapper: (_RunData data, _) => data.over,
          yValueMapper: (_RunData data, _) => data.runs,
          name: 'Runs',
          markerSettings: const MarkerSettings(isVisible: true),
        ),
      ],
    );
  }

  List<_RunData> _calculateRunRateData(Innings inn) {
    if (inn.balls.isEmpty) return [];

    List<_RunData> data = [];
    int cumulativeRuns = 0;
    int legalBalls = 0;

    data.add(_RunData(0, 0)); // Start point

    for (var ball in inn.balls) {
      if (ball.isLegalDelivery) {
        legalBalls++;
      }

      // Add runs (including extras if any)
      // Note: Ball entities usually have runs pre-calculated or stored.
      // Assuming 'totalRuns' on ball is cumulative? No, Ball.totalRuns is for that ball.
      cumulativeRuns += ball.totalRuns; // Use getter on Ball

      if (ball.isLegalDelivery && legalBalls % 6 == 0) {
        // End of over
        final overNum = legalBalls / 6;
        data.add(_RunData(overNum, cumulativeRuns.toDouble()));
      }
    }

    // Add current partial over if applicable
    if (legalBalls % 6 != 0) {
      final overNum = legalBalls / 6;
      data.add(_RunData(overNum, cumulativeRuns.toDouble()));
    }

    return data;
  }
}

class _RunData {
  final double over;
  final double runs;

  _RunData(this.over, this.runs);
}
