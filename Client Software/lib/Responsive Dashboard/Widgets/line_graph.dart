import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

void main() => runApp(const LineApp());

class LineApp extends StatelessWidget {
  const LineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Expense Line Graph'),
        ),
        body: const Padding(
          padding: EdgeInsets.all(16.0),
          child: LineChartRepresentation(),
        ),
      ),
    );
  }
}

class LineChartRepresentation extends StatelessWidget {
  const LineChartRepresentation({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: double.infinity, // Ensures the graph takes up the full height
      width: double.infinity, // Ensures the graph fills the horizontal space
      child: LineChart(
        LineChartData(
          minY: 0, // Minimum Y-axis value
          maxY: 160, // Extended maximum Y-axis value to provide extra space
          lineBarsData: [
            // Profit line
            LineChartBarData(
              spots: _generateProfitDataPoints(),
              isCurved: true,
              color: Colors.green,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 4,
                    color: Colors.green,
                    strokeWidth: 1,
                    strokeColor: Colors.black,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [Colors.green.withOpacity(0.3), Colors.transparent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            // Loss line
            LineChartBarData(
              spots: _generateLossDataPoints(),
              isCurved: true,
              color: Colors.red,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 4,
                    color: Colors.red,
                    strokeWidth: 1,
                    strokeColor: Colors.black,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  // ignore: deprecated_member_use
                  colors: [Colors.red.withOpacity(0.3), Colors.transparent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(
            drawHorizontalLine: true,
            horizontalInterval: 20,
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 20,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${value.toInt()}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final months = [
                    'Jan',
                    'Feb',
                    'Mar',
                    'Apr',
                    'May',
                    'Jun',
                    'Jul',
                    'Aug',
                    'Sep',
                    'Oct',
                    'Nov',
                    'Dec',
                    'Jan',
                    'Feb',
                    'Mar',
                    'Apr',
                    'May',
                    'Jun',
                    'Jul',
                    'Aug',
                    'Sep',
                    'Oct',
                    'Nov',
                    'Dec'
                  ];
                  if (value.toInt() >= 0 && value.toInt() < months.length) {
                    return Text(
                      months[value.toInt()],
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<FlSpot> _generateProfitDataPoints() {
    final List<double> profitValues = [
      20,
      35,
      50,
      90,
      60,
      40,
      25,
      15,
      70,
      90,
      70,
      60,
      80,
      95,
      110,
      140,
      100,
      75,
      60,
      50,
      120,
      130,
      110,
      100
    ];
    return List.generate(profitValues.length, (index) {
      return FlSpot(index.toDouble(), profitValues[index]);
    });
  }

  List<FlSpot> _generateLossDataPoints() {
    final List<double> lossValues = [
      10,
      20,
      30,
      60,
      40,
      20,
      10,
      5,
      35,
      50,
      30,
      20,
      25,
      30,
      40,
      70,
      50,
      35,
      25,
      20,
      60,
      75,
      50,
      40
    ];
    return List.generate(lossValues.length, (index) {
      return FlSpot(index.toDouble(), lossValues[index]);
    });
  }
}
