import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({Key? key}) : super(key: key);

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  bool isLoading = true;

  int totalReports = 0;

  Map<String, int> prioritySummary = {"High": 0, "Medium": 0, "Low": 0};

  Map<String, int> severitySummary = {"High": 0, "Medium": 0, "Low": 0};

  List<FlSpot> trendSpots = [];

  @override
  void initState() {
    super.initState();
    loadInsights();
  }

  Future<void> loadInsights() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('reports')
        .where('ml_status', isEqualTo: 'completed')
        .get();

    totalReports = snapshot.docs.length;

    Map<int, int> dayCounter = {};

    int index = 0;

    for (var doc in snapshot.docs) {
      final data = doc.data();

      final priority = data["ml_priority"];
      final severity = data["ml_severity"];

      if (prioritySummary.containsKey(priority)) {
        prioritySummary[priority] = prioritySummary[priority]! + 1;
      }

      if (severitySummary.containsKey(severity)) {
        severitySummary[severity] = severitySummary[severity]! + 1;
      }

      dayCounter[index] = (dayCounter[index] ?? 0) + 1;
      index++;
    }

    trendSpots = dayCounter.entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.toDouble()))
        .toList();

    setState(() {
      isLoading = false;
    });
  }

  Widget statCard(String title, int value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: color.withOpacity(0.25),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: color.withOpacity(0.4), blurRadius: 10)],
        ),

        child: Column(
          children: [
            TweenAnimationBuilder(
              tween: Tween(begin: 0, end: value),
              duration: const Duration(milliseconds: 800),
              builder: (c, val, _) {
                return Text(
                  val.toInt().toString(),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                );
              },
            ),

            const SizedBox(height: 5),

            Text(title, style: const TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }

  Widget glassContainer(Widget child) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),

      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),

        child: Container(
          padding: const EdgeInsets.all(20),

          margin: const EdgeInsets.only(bottom: 20),

          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),

            borderRadius: BorderRadius.circular(20),

            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),

          child: child,
        ),
      ),
    );
  }

  Widget buildAdvancedPie(String title, Map<String, int> data) {
    final total = data["High"]! + data["Medium"]! + data["Low"]!;

    double percent(int value) {
      if (total == 0) return 0;
      return (value / total) * 100;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),

      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),

        child: Container(
          padding: const EdgeInsets.all(20),

          margin: const EdgeInsets.only(bottom: 20),

          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),

            borderRadius: BorderRadius.circular(20),

            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              /// TITLE
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 20),

              /// PIE + LEGEND
              Row(
                children: [
                  /// PIE CHART
                  Expanded(
                    child: SizedBox(
                      height: 200,

                      child: PieChart(
                        PieChartData(
                          centerSpaceRadius: 40,

                          sectionsSpace: 3,

                          sections: [
                            PieChartSectionData(
                              value: data["High"]!.toDouble(),
                              color: Colors.redAccent,
                              radius: 60,
                              title:
                                  "${percent(data["High"]!).toStringAsFixed(1)}%",
                              titleStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            PieChartSectionData(
                              value: data["Medium"]!.toDouble(),
                              color: Colors.orangeAccent,
                              radius: 60,
                              title:
                                  "${percent(data["Medium"]!).toStringAsFixed(1)}%",
                              titleStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            PieChartSectionData(
                              value: data["Low"]!.toDouble(),
                              color: Colors.greenAccent,
                              radius: 60,
                              title:
                                  "${percent(data["Low"]!).toStringAsFixed(1)}%",
                              titleStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 20),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      legendItem(Colors.redAccent, "High", data["High"]!),

                      const SizedBox(height: 10),

                      legendItem(
                        Colors.orangeAccent,
                        "Medium",
                        data["Medium"]!,
                      ),

                      const SizedBox(height: 10),

                      legendItem(Colors.greenAccent, "Low", data["Low"]!),

                      const SizedBox(height: 20),

                      Text(
                        "Total: $total",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget trendGraph() {
    return SizedBox(
      height: 220,

      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: true),

          borderData: FlBorderData(show: false),

          titlesData: const FlTitlesData(show: false),

          lineBarsData: [
            LineChartBarData(
              spots: trendSpots,

              isCurved: true,

              dotData: const FlDotData(show: false),

              barWidth: 4,

              color: Colors.cyanAccent,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,

      appBar: AppBar(
        title: const Text("ML Insights"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E3A8A), Color(0xFF312E81), Color(0xFF1E1B4B)],

            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: SafeArea(
          child: isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),

                  child: Column(
                    children: [
                      Row(
                        children: [
                          statCard("Reports", totalReports, Colors.blue),

                          const SizedBox(width: 12),

                          statCard(
                            "High Priority",
                            prioritySummary["High"]!,
                            Colors.red,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      glassContainer(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Priority Distribution",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),

                            const SizedBox(height: 10),

                            buildAdvancedPie("", prioritySummary),
                          ],
                        ),
                      ),

                      glassContainer(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Severity Distribution",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),

                            const SizedBox(height: 10),

                            buildAdvancedPie("", severitySummary),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget legendItem(Color color, String title, int value) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),

        const SizedBox(width: 8),

        Text(
          "$title : $value",
          style: const TextStyle(color: Colors.white, fontSize: 15),
        ),
      ],
    );
  }
}
