import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/museum_data.dart';
import 'detail_page.dart';

class NearbyPage extends StatefulWidget {
  const NearbyPage({super.key});

  @override
  State<NearbyPage> createState() => _NearbyPageState();
}

class _NearbyPageState extends State<NearbyPage> {
  Position? currentPosition;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  // 🔥 AMBIL LOKASI USER
  Future<void> _initLocation() async {
    try {
      bool serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception("GPS tidak aktif");
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception("Permission ditolak permanen");
      }

      final pos = await Geolocator.getCurrentPosition();

      setState(() {
        currentPosition = pos;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      debugPrint("ERROR LOCATION: $e");
    }
  }

  // 📏 HITUNG JARAK (KM)
  double calculateDistance(lat1, lon1, lat2, lon2) {
    return Geolocator.distanceBetween(
          lat1,
          lon1,
          lat2,
          lon2,
        ) /
        1000;
  }

  // 🧭 OPEN GOOGLE MAPS
  Future<void> openMaps(lat, lng) async {
    final Uri url = Uri.parse(
        "https://www.google.com/maps/dir/?api=1&destination=$lat,$lng");

    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (currentPosition == null) {
      return const Scaffold(
        body: Center(child: Text("Gagal mendapatkan lokasi 😢")),
      );
    }

    final userLat = currentPosition!.latitude;
    final userLng = currentPosition!.longitude;

    // 🔥 SORT BY NEAREST
    final sortedMuseums = [...museumList];
    sortedMuseums.sort((a, b) {
      final distA =
          calculateDistance(userLat, userLng, a.lat, a.lng);
      final distB =
          calculateDistance(userLat, userLng, b.lat, b.lng);
      return distA.compareTo(distB);
    });

    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF5),

      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFDF5),
        elevation: 0,
        title: const Text(
          "Nearby Museum",
          style: TextStyle(
            color: Color(0xFF4E342E),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Column(
        children: [

          // 🗺️ MAP
          SizedBox(
            height: 300,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: LatLng(userLat, userLng),
                initialZoom: 13,
              ),
              children: [

                TileLayer(
                  urlTemplate:
                      "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                  userAgentPackageName: 'com.example.app',
                ),

                MarkerLayer(
                  markers: [

                    // 📍 USER
                    Marker(
                      point: LatLng(userLat, userLng),
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.my_location,
                        color: Colors.blue,
                        size: 30,
                      ),
                    ),

                    // 📍 MUSEUM
                    ...sortedMuseums.map((museum) {
                      return Marker(
                        point: LatLng(museum.lat, museum.lng),
                        width: 40,
                        height: 40,
                        child: GestureDetector(
                          onTap: () {
                            _showMuseumBottomSheet(museum);
                          },
                          child: const Icon(
                            Icons.location_on,
                            color: Colors.red,
                            size: 35,
                          ),
                        ),
                      );
                    }).toList()
                  ],
                ),
              ],
            ),
          ),

          // 📋 LIST NEARBY
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sortedMuseums.length,
              itemBuilder: (context, index) {
                final museum = sortedMuseums[index];

                final distance = calculateDistance(
                  userLat,
                  userLng,
                  museum.lat,
                  museum.lng,
                );

                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage:
                        NetworkImage(museum.image),
                  ),
                  title: Text(museum.name),
                  subtitle: Text(
                      "${distance.toStringAsFixed(1)} km • ${museum.location}"),
                  trailing: IconButton(
                    icon: const Icon(Icons.directions),
                    onPressed: () =>
                        openMaps(museum.lat, museum.lng),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            DetailPage(museum: museum),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // 🔥 BOTTOM SHEET
  void _showMuseumBottomSheet(museum) {
    final distance = calculateDistance(
      currentPosition!.latitude,
      currentPosition!.longitude,
      museum.lat,
      museum.lng,
    );

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Text(
                museum.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 6),

              Text(museum.location,
                  style: const TextStyle(color: Colors.grey)),

              const SizedBox(height: 10),

              Text("${distance.toStringAsFixed(1)} km dari kamu"),

              const SizedBox(height: 16),

              Row(
                children: [

                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                DetailPage(museum: museum),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFF361F1A),
                      ),
                      child: const Text("Detail",
                          style:
                              TextStyle(color: Colors.white)),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          openMaps(museum.lat, museum.lng),
                      child: const Text("Arah"),
                    ),
                  ),
                ],
              )
            ],
          ),
        );
      },                                  
    );
  }
}