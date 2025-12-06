import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:developer';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';

class CurrentLocationPolylineMap extends StatefulWidget {
  const CurrentLocationPolylineMap({super.key});

  @override
  State<CurrentLocationPolylineMap> createState() => _CurrentLocationPolylineMapState();
}

class _CurrentLocationPolylineMapState extends State<CurrentLocationPolylineMap> {
  GoogleMapController? _mapController;
  Position? _currentPosition;
  StreamSubscription<Position>? _positionStream;
  final Set<Marker> _markers = {};

  final List<LatLng> _polylineCoordinates = [];
  final Set<Polyline> _polylines = {};

  String _currentAddress = "";

  @override
  void initState() {
    _initLocationStream();
    super.initState();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    super.dispose();
  }

  Future<void> _getAddressFromLatLng(Position position) async {
    try {
      List<Placemark> placemarks =
      await placemarkFromCoordinates(position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        setState(() {
          _currentAddress =
          "${place.street}, ${place.locality}, ${place.subAdministrativeArea}, ${place.country}";
        });
      }
    } catch (e) {
      log("Error getting address: $e");
      setState(() {
        _currentAddress = "Unknown Location";
      });
    }
  }

  void _initLocationStream() async {
    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    Timer.periodic(const Duration(seconds: 10), (timer) async {
      try {
        Position position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              distanceFilter: 5,
              accuracy: LocationAccuracy.high,
            ));

        log("Position: ${position.latitude}, ${position.longitude}");

        _getAddressFromLatLng(position);

        setState(() {
          _currentPosition = position;

          _markers.clear();
          _markers.add(Marker(
            markerId: const MarkerId('current_location'),
            position: LatLng(position.latitude, position.longitude),
            infoWindow: InfoWindow(
                title:
                "Latitude: ${position.latitude}, Longitude: ${position.longitude}"),
          ));

          _polylineCoordinates
              .add(LatLng(position.latitude, position.longitude));

          _polylines.clear();
          _polylines.add(Polyline(
            polylineId: const PolylineId('route'),
            points: _polylineCoordinates,
            color: Colors.blue,
            width: 5,
          ));

          if (_mapController != null) {
            _mapController!.animateCamera(
              CameraUpdate.newLatLng(
                LatLng(position.latitude, position.longitude),
              ),
            );
          }
        });
      } catch (e) {
        log("Error getting location: $e");
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,

        appBar: AppBar(
          backgroundColor: Colors.blue.shade100,
          centerTitle: true,
          title: const Text("Live Tracking Map"),
        ),
        body: _currentPosition == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: LatLng(_currentPosition!.latitude,
                        _currentPosition!.longitude),
                    zoom: 14,
                  ),
                  markers: _markers,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: true,
                  zoomControlsEnabled: false,
                  polylines: _polylines,
                  onMapCreated: (controller) => _mapController = controller,
                ),
              ),
            ),
            Container(
              padding:
              const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              color: Colors.blue.shade200,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Address: $_currentAddress",
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Latitude: ${_currentPosition!.latitude}, Longitude: ${_currentPosition!.longitude}",
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

}