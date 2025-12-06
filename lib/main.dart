import 'package:flutter/material.dart';
import 'package:ostad_flutter_project/presentation/view/current_location_polyline_map.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false,
      title: 'Ostad Map Task',
      home: CurrentLocationPolylineMap(),
    );
  }
}

