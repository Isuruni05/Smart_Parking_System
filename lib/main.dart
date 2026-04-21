import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const SmartParkingApp());
}

class SmartParkingApp extends StatelessWidget {
  const SmartParkingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Parking',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[200],
      ),
      home: const ParkingScreen(),
    );
  }
}

class ParkingScreen extends StatefulWidget {
  const ParkingScreen({super.key});

  @override
  State<ParkingScreen> createState() => _ParkingScreenState();
}

class _ParkingScreenState extends State<ParkingScreen> {
  Map<String, String> spots = {
    "Spot1": "Loading...",
    "Spot2": "Loading...",
    "Spot3": "Loading...",
    "Spot4": "Loading...",
  };

  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  @override
  void initState() {
    super.initState();

    _dbRef.onValue.listen((DatabaseEvent event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;

      if (data != null) {
        setState(() {
          spots["Spot1"] =
              data["Spot1"]?.toString().replaceAll('"', '') ?? "ERROR";
          spots["Spot2"] =
              data["Spot2"]?.toString().replaceAll('"', '') ?? "ERROR";
          spots["Spot3"] =
              data["Spot3"]?.toString().replaceAll('"', '') ?? "ERROR";
          spots["Spot4"] =
              data["Spot4"]?.toString().replaceAll('"', '') ?? "ERROR";
        });
      }
    });
  }

  int get availableSpotsCount {
    int count = 0;
    spots.forEach((key, value) {
      if (value == "EMPTY") count++;
    });
    return count;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Smart Parking System",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    "Available Spots",
                    style: TextStyle(fontSize: 20, color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "$availableSpotsCount / 4",
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueAccent,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                children: [
                  _buildParkingBox("Spot 1", spots["Spot1"]!),
                  _buildParkingBox("Spot 2", spots["Spot2"]!),
                  _buildParkingBox("Spot 3", spots["Spot3"]!),
                  _buildParkingBox("Spot 4", spots["Spot4"]!),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParkingBox(String spotName, String status) {
    Color boxColor;
    IconData statusIcon;

    if (status == "OCCUPIED") {
      boxColor = Colors.redAccent;
      statusIcon = Icons.directions_car;
    } else if (status == "EMPTY") {
      boxColor = Colors.green;
      statusIcon = Icons.local_parking;
    } else {
      boxColor = Colors.grey;
      statusIcon = Icons.hourglass_empty;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      decoration: BoxDecoration(
        color: boxColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 5)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(statusIcon, color: Colors.white, size: 50),
          const SizedBox(height: 10),
          Text(
            spotName,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            status,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
