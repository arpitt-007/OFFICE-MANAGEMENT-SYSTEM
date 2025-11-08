import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:sqflite/sqflite.dart';
//import 'package:path/path.dart';
import 'package:intl/intl.dart';

void main() => runApp(const LineChartApp());

class LineChartApp extends StatelessWidget {
  const LineChartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Income Line Graph'),
        ),
        body: const Padding(
          padding: EdgeInsets.all(16.0),
          child: LineChartRepresentation(),
        ),
      ),
    );
  }
}

class LineChartRepresentation extends StatefulWidget {
  const LineChartRepresentation({super.key});

  @override
  State<LineChartRepresentation> createState() =>
      _LineChartRepresentationState();
}

class _LineChartRepresentationState extends State<LineChartRepresentation> {
  List<FlSpot> incomeDataPoints = [];
  List<String> bottomTitles = [];

  @override
  void initState() {
    super.initState();
    fetchIncomeData();
  }

  Future<void> fetchIncomeData() async {
    try {
      // Define the database path
      String dbPath =
          r'E:\PROJECT I\Employee Software\oms_x\.dart_tool\sqflite_common_ffi\databases\records.db';
      print("Database path: $dbPath");
      Database db = await openDatabase(dbPath);

      // Query income data ordered by timestamp
      List<Map<String, dynamic>> results = await db.query(
        'input_data', // Ensure this is the correct table name
        columns: ['timeStamp', 'income'],
        orderBy: 'timeStamp ASC',
      );

      if (results.isEmpty) {
        print("No data found in the database.");
      }

      // Map the results to FlSpot and prepare bottom titles
      List<FlSpot> dataPoints = [];
      List<String> titles = [];

      for (var record in results) {
        String? timestampText = record['timeStamp'] as String?;
        String? incomeText = record['income'] as String?;

        if (timestampText != null && incomeText != null) {
          double? income = double.tryParse(incomeText);

          // Parse MM-YYYY format manually
          List<String> parts = timestampText.split('-');
          if (parts.length == 2) {
            int? month = int.tryParse(parts[0]);
            int? year = int.tryParse(parts[1]);

            if (month != null && year != null && income != null) {
              DateTime dateTime = DateTime(year, month);
              dataPoints.add(FlSpot(dataPoints.length.toDouble(), income));
              titles.add(DateFormat('MMM').format(dateTime)); // "Jan 2025"
            } else {
              print(
                  "Invalid data - Timestamp: $timestampText, Income: $incomeText");
            }
          }
        } else {
          print("Null data found in record: $record");
        }
      }

      //await db.close();

      setState(() {
        incomeDataPoints = dataPoints;
        bottomTitles = titles;
      });

      print("Data points: $dataPoints");
    } catch (e) {
      print("Error fetching data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: double.infinity,
      width: double.infinity,
      child: LineChart(
        LineChartData(
          minY: 0,
          lineBarsData: [
            LineChartBarData(
              spots: incomeDataPoints,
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
          ],
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(
            drawHorizontalLine: true,
            horizontalInterval: 2000,
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 2000,
                reservedSize: 50,
                getTitlesWidget: (value, meta) {
                  return Text(
                    'Rs.${value.toInt()}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  int index = value.toInt();
                  if (index >= 0 && index < bottomTitles.length) {
                    return Text(
                      bottomTitles[index],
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
}
