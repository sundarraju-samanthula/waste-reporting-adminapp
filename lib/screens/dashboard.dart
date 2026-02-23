import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../services/ml_services.dart';
import 'insights.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({Key? key}) : super(key: key);

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard>
    with SingleTickerProviderStateMixin {
  bool isLoading = false;

  late AnimationController refreshController;

  @override
  void initState() {
    super.initState();

    refreshController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    refreshController.dispose();
    super.dispose();
  }

  /// RUN ML
  void runMLProcess() async {
    if (isLoading) return;

    setState(() => isLoading = true);

    try {
      await MLService.runML();

      setState(() => isLoading = false);

      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const InsightsScreen()),
      );
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  /// REFRESH ICON
  Widget refreshIcon() {
    return FadeTransition(
      opacity: refreshController,
      child: const Icon(Icons.sync, color: Colors.white),
    );
  }

  /// STAT CARD

  Widget statCard(String title, int count, Color color) {
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),

        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: color.withOpacity(.25),

          borderRadius: BorderRadius.circular(16),

          boxShadow: [BoxShadow(color: color.withOpacity(.6), blurRadius: 10)],
        ),

        child: Column(
          children: [
            TweenAnimationBuilder(
              tween: Tween(begin: 0, end: count),

              duration: const Duration(milliseconds: 600),

              builder: (context, value, child) {
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(
                    fontSize: 22,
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

  /// STATUS CHIP

  Widget chip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),

      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
    );
  }

  /// BADGE

  Widget badge(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),

      decoration: BoxDecoration(
        color: color.withOpacity(.9),
        borderRadius: BorderRadius.circular(12),
      ),

      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 10, color: Colors.white70),
          ),

          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// GOOGLE MAP OPEN

  void openMap(double lat, double lng) {
    launchUrl(
      Uri.parse("https://www.google.com/maps/search/?api=1&query=$lat,$lng"),
    );
  }

  /// REPORT CARD

  Widget reportCard(Map<String, dynamic> data) {
    final status = data["ml_status"] ?? "pending";

    final severity = data["ml_severity"] ?? "-";

    final priority = data["ml_priority"] ?? "-";

    final lat = (data["latitude"] ?? 0).toDouble();
    final lng = (data["longitude"] ?? 0).toDouble();

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),

      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),

        child: Container(
          padding: const EdgeInsets.all(16),

          margin: const EdgeInsets.symmetric(vertical: 8),

          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.08),

            borderRadius: BorderRadius.circular(16),

            border: Border.all(color: Colors.white24),
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              /// HEADER
              Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.white),

                  const SizedBox(width: 8),

                  Expanded(
                    child: Text(
                      data["area_type"] ?? "Unknown",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  status == "completed"
                      ? chip("COMPLETED", Colors.greenAccent)
                      : chip("PENDING", Colors.orangeAccent),
                ],
              ),

              const SizedBox(height: 12),

              /// MINI MAP
              SizedBox(
                height: 140,

                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),

                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: LatLng(lat, lng),
                      initialZoom: 15,
                    ),

                    children: [
                      TileLayer(
                        urlTemplate:
                            "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                      ),

                      MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(lat, lng),
                            width: 40,
                            height: 40,
                            child: const Icon(
                              Icons.location_pin,
                              color: Colors.red,
                              size: 35,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              /// DETAILS
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        textLine("Population", data["population"]),

                        textLine("Nearby Houses", data["nearby_houses"]),

                        textLine("Latitude", lat),

                        textLine("Longitude", lng),
                      ],
                    ),
                  ),

                  const SizedBox(width: 10),

                  Column(
                    children: [
                      badge("Severity", severity, Colors.redAccent),

                      const SizedBox(height: 8),

                      badge("Priority", priority, Colors.blueAccent),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,

                child: ElevatedButton.icon(
                  icon: const Icon(Icons.map),

                  label: const Text("Open in Google Maps"),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  onPressed: () {
                    openMap(lat, lng);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget textLine(String title, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),

      child: Text(
        "$title : $value",
        style: const TextStyle(color: Colors.white70),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,

      appBar: AppBar(
        title: const Text("Dashboard"),

        backgroundColor: Colors.transparent,

        elevation: 0,

        centerTitle: true,

        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 15),
            child: refreshIcon(),
          ),
        ],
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
          child: Column(
            children: [
              const SizedBox(height: 15),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),

                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('reports')
                      .snapshots(),

                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const SizedBox();
                    }

                    final docs = snapshot.data!.docs;

                    int total = docs.length;

                    int pending = docs.where((d) {
                      final data = d.data() as Map<String, dynamic>;

                      return (data["ml_status"] ?? "pending") == "pending";
                    }).length;

                    int completed = docs.where((d) {
                      final data = d.data() as Map<String, dynamic>;

                      return (data["ml_status"] ?? "pending") == "completed";
                    }).length;

                    return Row(
                      children: [
                        statCard("Total", total, Colors.blue),

                        const SizedBox(width: 10),

                        statCard("Pending", pending, Colors.orange),

                        const SizedBox(width: 10),

                        statCard("Completed", completed, Colors.green),
                      ],
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              /// LIST
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),

                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('reports')
                        .orderBy('created_at', descending: true)
                        .snapshots(),

                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        );
                      }

                      final reports = snapshot.data!.docs;

                      if (reports.isEmpty) {
                        return const Center(
                          child: Text(
                            "No Reports Available",
                            style: TextStyle(color: Colors.white),
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: reports.length,

                        itemBuilder: (context, index) {
                          final data =
                              reports[index].data() as Map<String, dynamic>;

                          return reportCard(data);
                        },
                      );
                    },
                  ),
                ),
              ),

              /// BUTTON
              Container(
                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(.2),

                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(25),
                  ),
                ),

                child: SizedBox(
                  width: double.infinity,

                  height: 60,

                  child: ElevatedButton(
                    onPressed: isLoading ? null : runMLProcess,

                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),

                      padding: EdgeInsets.zero,
                    ),

                    child: Ink(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF06B6D4), Color(0xFF3B82F6)],
                        ),

                        borderRadius: BorderRadius.all(Radius.circular(18)),
                      ),

                      child: Center(
                        child: isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                "Run ML Analysis",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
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
