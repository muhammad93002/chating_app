import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/gpa_calculator_service.dart';
import '../utils/gpa_theme.dart';

class ProgressGraphScreen extends StatelessWidget {
  const ProgressGraphScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final semesters = context.watch<GPACalculatorService>().semesters;

    return Scaffold(
      backgroundColor: GPAAppTheme.backgroundColor,
      appBar: AppBar(
        title: Text('Progress Analytics', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'GPA Trend',
                style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Visualize your performance across semesters.',
                style: GoogleFonts.outfit(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 300,
                child: semesters.isEmpty
                    ? Center(child: Text('Add semesters to see trend', style: GoogleFonts.outfit(color: Colors.grey)))
                    : LineChart(
                        LineChartData(
                          gridData: const FlGridData(show: false),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                getTitlesWidget: (val, meta) => Text(
                                  val.toStringAsFixed(1),
                                  style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey),
                                ),
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (val, meta) {
                                  int index = val.toInt();
                                  if (index >= 0 && index < semesters.length) {
                                    return Text(
                                      'S${index + 1}',
                                      style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey),
                                    );
                                  }
                                  return const Text('');
                                },
                              ),
                            ),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          ),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: semesters
                                  .asMap()
                                  .entries
                                  .map((e) => FlSpot(e.key.toDouble(), e.value.semesterGPA))
                                  .toList(),
                              isCurved: true,
                              color: GPAAppTheme.primaryColor,
                              barWidth: 4,
                              isStrokeCapRound: true,
                              dotData: const FlDotData(show: true),
                              belowBarData: BarAreaData(
                                show: true,
                                color: GPAAppTheme.primaryColor.withOpacity(0.1),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
