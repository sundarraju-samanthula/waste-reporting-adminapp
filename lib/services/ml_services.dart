// // import 'dart:convert';
// // import 'package:http/http.dart' as http;

// // class MLService {
// //   // Android Emulator
// //   static const String baseUrl = "https://ml-reporting.onrender.com";

// //   Future<Map<String, dynamic>> predict(Map<String, dynamic> data) async {
// //     final response = await http.post(
// //       Uri.parse("$baseUrl/predict"),
// //       headers: {"Content-Type": "application/json"},
// //       body: jsonEncode(data),
// //     );

// //     if (response.statusCode == 200) {
// //       final decoded = jsonDecode(response.body);
// //       return decoded["result"];
// //     } else {
// //       throw Exception("ML prediction failed");
// //     }
// //   }
// // }
// import 'dart:convert';
// import 'package:http/http.dart' as http;

// class MLService {
//   // 🔁 Replace with your Railway URL
//   static const String baseUrl = "https://mlreporting-production.up.railway.app";

//   /// Run ML on all stored reports
//   static Future<Map<String, dynamic>> runML() async {
//     final response = await http.post(
//       Uri.parse("$baseUrl/run-ml"),
//       headers: {"Content-Type": "application/json"},
//     );

//     if (response.statusCode == 200) {
//       return jsonDecode(response.body);
//     } else {
//       throw Exception("Failed to run ML");
//     }
//   }

//   /// Fetch Insights after ML run
//   static Future<Map<String, dynamic>> fetchInsights() async {
//     final response = await http.get(
//       Uri.parse("$baseUrl/insights"),
//       headers: {"Content-Type": "application/json"},
//     );

//     if (response.statusCode == 200) {
//       return jsonDecode(response.body);
//     } else {
//       throw Exception("Failed to fetch insights");
//     }
//   }
// }
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

class MLService {
  static const String baseUrl = "https://mlreporting-production.up.railway.app";

  /// 🔥 Run ML for all pending reports
  static Future<Map<String, dynamic>> runML() async {
    try {
      final firestore = FirebaseFirestore.instance;

      // 1️⃣ Get all pending reports
      final snapshot = await firestore
          .collection('reports')
          .where('ml_status', isEqualTo: 'pending')
          .get();

      if (snapshot.docs.isEmpty) {
        return {
          "status": "success",
          "message": "No pending reports found",
          "processed": 0,
        };
      }

      int processedCount = 0;

      // 2️⃣ Loop through each report
      for (var doc in snapshot.docs) {
        final data = doc.data();

        final response = await http.post(
          Uri.parse("$baseUrl/predict"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "latitude": data["latitude"],
            "longitude": data["longitude"],
            "area_type": data["area_type"],
            "population": data["population"],
            "nearby_houses": data["nearby_houses"],
            "road_accessibility": data["road_accessibility"],
          }),
        );

        if (response.statusCode == 200) {
          final result = jsonDecode(response.body);

          final severity = result["result"]["severity"];
          final priority = result["result"]["priority"];

          // 3️⃣ Update Firestore document
          await firestore.collection('reports').doc(doc.id).update({
            "ml_severity": severity,
            "ml_priority": priority,
            "ml_status": "completed",
          });

          processedCount++;
        } else {
          print("ML API Error: ${response.body}");
        }
      }

      return {
        "status": "success",
        "processed": processedCount,
        "message": "ML Processing Completed",
      };
    } catch (e) {
      return {"status": "error", "message": e.toString()};
    }
  }
}
