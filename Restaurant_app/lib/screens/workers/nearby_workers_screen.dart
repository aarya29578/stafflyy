import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/theme/app_theme.dart';
import '../../services/messaging_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// NearbyWorkersScreen — flutter_map + OpenStreetMap
// No API key. No billing. No Google Maps SDK.
// ─────────────────────────────────────────────────────────────────────────────

class NearbyWorkersScreen extends StatefulWidget {
  final Function(String, {Map<String, dynamic>? data}) onNavigate;
  final Function? goBack;

  const NearbyWorkersScreen({
    super.key,
    required this.onNavigate,
    this.goBack,
  });

  @override
  State<NearbyWorkersScreen> createState() => _NearbyWorkersScreenState();
}

class _NearbyWorkersScreenState extends State<NearbyWorkersScreen> {
  final MapController _mapController = MapController();

  // GPS state
  double? _currentLat;
  double? _currentLng;

  // Workers + markers
  List<Map<String, dynamic>> _availableWorkers = [];
  StreamSubscription<QuerySnapshot>? _workersSubscription;

  // Zoom level for responsive markers
  double _currentZoom = 15.0;

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  @override
  void dispose() {
    _workersSubscription?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  // ────────────────────────────────────────────────────────────────────────────
  // STEP 1 — LOCATION PERMISSION + GPS FETCH
  // ────────────────────────────────────────────────────────────────────────────
  Future<void> _initLocation() async {
    if (!mounted) return;

    // Check permission
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint('Location permission denied');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint('Location permission denied forever');
      return;
    }

    // Fetch live GPS
    try {
      final Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (!mounted) return;
      setState(() {
        _currentLat = pos.latitude;
        _currentLng = pos.longitude;
      });

      print("Location fetched: $_currentLat, $_currentLng");

      // Start workers stream
      _startWorkersStream();
    } catch (e) {
      debugPrint('Could not get GPS location: $e');
    }
  }

  // ────────────────────────────────────────────────────────────────────────────
  // STEP 2 — FIRESTORE REAL-TIME WORKERS (isAvailable == true)
  // ────────────────────────────────────────────────────────────────────────────
  void _startWorkersStream() {
    if (_currentLat == null || _currentLng == null) return;
    _workersSubscription?.cancel();

    debugPrint(
        '[NearbyWorkers] Starting Firestore workers stream (isVisible == true)');

    _workersSubscription = FirebaseFirestore.instance
        .collection('workers')
        .where('isVisible', isEqualTo: true)
        .snapshots()
        .listen(
      (QuerySnapshot snapshot) {
        if (!mounted) return;
        debugPrint(
            '[NearbyWorkers] Stream fired — docs count: ${snapshot.docs.length}');

        final List<Map<String, dynamic>> workers = [];

        for (final DocumentSnapshot doc in snapshot.docs) {
          final data = doc.data() as Map<String, dynamic>;
          debugPrint(
              '[NearbyWorkers] Worker doc id=${doc.id} isVisible=${data["isVisible"]} location=${data["location"]}');

          if (data['isVisible'] != true) continue;

          // Read GeoPoint or {latitude, longitude} map
          double? wLat;
          double? wLng;
          final dynamic loc = data['location'];
          if (loc is GeoPoint) {
            wLat = loc.latitude;
            wLng = loc.longitude;
            debugPrint('[NearbyWorkers]   → GeoPoint lat=$wLat lng=$wLng');
          } else if (loc is Map) {
            wLat = (loc['latitude'] as num?)?.toDouble() ??
                (loc['lat'] as num?)?.toDouble();
            wLng = (loc['longitude'] as num?)?.toDouble() ??
                (loc['lng'] as num?)?.toDouble();
            debugPrint(
                '[NearbyWorkers]   → Map lat=$wLat lng=$wLng (raw loc=$loc)');
          } else {
            debugPrint(
                '[NearbyWorkers]   → location is null or unrecognised type: ${loc.runtimeType}');
          }

          double? distKm;
          if (wLat != null && wLng != null) {
            distKm = Geolocator.distanceBetween(
                    _currentLat!, _currentLng!, wLat, wLng) /
                1000.0;
          }

          workers.add({
            'id': doc.id,
            'name': data['name'] ?? data['fullName'] ?? 'Unknown',
            'role': data['role'] ?? data['jobRole'] ?? 'Worker',
            'rating': (data['rating'] as num?)?.toDouble() ?? 0.0,
            'totalJobs': data['totalJobs'] ?? 0,
            'photoUrl': data['photoUrl'] ?? data['profilePicture'],
            'hourlyRate': (data['hourlyRate'] as num?)?.toDouble() ?? 0.0,
            'skills': data['skills'] ?? [],
            'distance': distKm,
            'lat': wLat,
            'lng': wLng,
          });
        }

        // Sort nearest first
        workers.sort((a, b) {
          final da = a['distance'] as double?;
          final db = b['distance'] as double?;
          if (da == null) return 1;
          if (db == null) return -1;
          return da.compareTo(db);
        });

        final withLocation = workers.where((w) => w['lat'] != null).length;
        debugPrint('[NearbyWorkers] ─── DIAGNOSTIC SUMMARY ───');
        debugPrint(
            '[NearbyWorkers] snapshot.docs.length = ${snapshot.docs.length}');
        debugPrint(
            '[NearbyWorkers] Workers total=${workers.length}, with location=$withLocation');
        for (final w in workers) {
          debugPrint('[NearbyWorkers] Worker id=${w["id"]} isVisible=true '
              'lat=${w["lat"]} lng=${w["lng"]} '
              'distance=${(w["distance"] as double?)?.toStringAsFixed(3)} km');
        }

        setState(() => _availableWorkers = workers);
      },
      onError: (e) => debugPrint('[NearbyWorkers] Stream ERROR: $e'),
    );
  }

  void _showWorkerDetails(Map<String, dynamic> worker) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _WorkerDetailSheet(
        worker: worker,
        onNavigate: widget.onNavigate,
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────────
  // BUILD
  // ────────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    print(
        "✅ BUILDING NEARBY_WORKERS_SCREEN (REAL FUNCTIONAL MAP WITH OPENSTREETMAP)");
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Column(
          children: [
            Flexible(
              flex: 5,
              child: _buildMapSection(),
            ),
            Flexible(
              flex: 4,
              child: _buildWorkerSection(),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final String subtitle = _currentLat == null
        ? 'Getting GPS location…'
        : '${_availableWorkers.length} available nearby • OpenStreetMap';

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0.5,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black87),
        onPressed: () => widget.goBack != null
            ? widget.goBack!()
            : widget.onNavigate('home'),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nearby Workers',
            style: TextStyle(
                color: Colors.black87,
                fontSize: 18,
                fontWeight: FontWeight.bold),
          ),
          Text(subtitle,
              style: const TextStyle(color: Colors.grey, fontSize: 11)),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.my_location_rounded, color: Colors.orange),
          tooltip: 'Refresh location',
          onPressed: _refreshLocation,
        ),
      ],
    );
  }

  // ────────────────────────────────────────────────────────────────────────────
  // MAP SECTION — flutter_map + OpenStreetMap tiles (no API key)
  // ────────────────────────────────────────────────────────────────────────────
  Widget _buildMapSection() {
    if (_currentLat == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // Scale markers with zoom level
    final double markerSize = (30.0 + (_currentZoom * 2.0)).clamp(32.0, 90.0);

    // Build worker markers list with diagnostics
    final List<Marker> workerMarkers = _availableWorkers
        .where((w) => w['lat'] != null && w['lng'] != null)
        .map((w) {
      debugPrint(
          '[NearbyWorkers] Rendering RED marker for ${w["name"]} at ${w["lat"]},${w["lng"]}');
      return Marker(
        point: LatLng((w['lat'] as double), (w['lng'] as double)),
        width: markerSize + 10,
        height: markerSize + 10,
        child: GestureDetector(
          onTap: () => _showWorkerDetails(w),
          child: Icon(
            Icons.location_pin,
            color: Colors.red,
            size: markerSize,
          ),
        ),
      );
    }).toList();

    debugPrint('[NearbyWorkers] workerMarkers.length=${workerMarkers.length} '
        '(zoom=$_currentZoom, markerSize=$markerSize)');

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(24),
      ),
      child: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: LatLng(_currentLat!, _currentLng!),
          initialZoom: 15,
          onPositionChanged: (MapPosition position, bool hasGesture) {
            final double? zoom = position.zoom;
            if (zoom != null && zoom != _currentZoom) {
              setState(() => _currentZoom = zoom);
            }
          },
        ),
        children: [
          TileLayer(
            urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
            userAgentPackageName: "com.staffly.restaurant",
          ),
          MarkerLayer(
            markers: [
              // Restaurant location — GREEN pin
              Marker(
                point: LatLng(_currentLat!, _currentLng!),
                width: markerSize + 10,
                height: markerSize + 10,
                child: Icon(
                  Icons.location_pin,
                  color: Colors.green,
                  size: markerSize,
                ),
              ),
              // Worker markers — RED pins, no labels
              ...workerMarkers,
            ],
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────────
  // WORKER SECTION
  // ────────────────────────────────────────────────────────────────────────────
  Widget _buildWorkerSection() {
    if (_availableWorkers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_search_rounded,
                size: 60, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            const Text(
              "No workers available nearby",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _availableWorkers.length,
      itemBuilder: (context, index) {
        final worker = _availableWorkers[index];
        final String name = worker['name'] ?? 'Unknown';

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _showWorkerDetails(worker),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.orange.shade100,
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ────────────────────────────────────────────────────────────────────────────
  // REFRESH LOCATION
  // ────────────────────────────────────────────────────────────────────────────
  Future<void> _refreshLocation() async {
    HapticFeedback.mediumImpact();

    try {
      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (!mounted) return;

      setState(() {
        _currentLat = position.latitude;
        _currentLng = position.longitude;
      });

      print("Location refreshed: $_currentLat, $_currentLng");

      _mapController.move(
        LatLng(_currentLat!, _currentLng!),
        16,
      );

      // Restart workers stream with new location
      _startWorkersStream();
    } catch (e) {
      debugPrint('Could not refresh GPS location: $e');
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WORKER TILE
// ─────────────────────────────────────────────────────────────────────────────
class _WorkerTile extends StatelessWidget {
  final Map<String, dynamic> worker;
  final VoidCallback onTap;
  const _WorkerTile({required this.worker, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final String name = worker['name'] ?? 'Unknown';
    final String role = worker['role'] ?? 'Worker';
    final double rating = (worker['rating'] as double?) ?? 0.0;
    final double? dist = worker['distance'] as double?;
    final String? photoUrl = worker['photoUrl'] as String?;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFEEEEEE)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x0D000000), blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Row(children: [
          // Avatar
          CircleAvatar(
            radius: 24,
            backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
            backgroundColor: AppTheme.primary.withValues(alpha: 0.15),
            child: photoUrl == null
                ? Text(name[0].toUpperCase(),
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary))
                : null,
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87),
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(role,
                    style:
                        const TextStyle(fontSize: 12, color: Colors.black45)),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.star, size: 13, color: Colors.amber),
                  const SizedBox(width: 2),
                  Text(rating.toStringAsFixed(1),
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w500)),
                  if (dist != null) ...[
                    const SizedBox(width: 10),
                    const Icon(Icons.location_on, size: 13, color: Colors.grey),
                    const SizedBox(width: 2),
                    Text('${dist.toStringAsFixed(1)} km',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ]),
              ],
            ),
          ),

          // Available badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: const Row(children: [
              Icon(Icons.circle, size: 7, color: Colors.green),
              SizedBox(width: 4),
              Text('Available',
                  style: TextStyle(
                      fontSize: 11,
                      color: Colors.green,
                      fontWeight: FontWeight.w600)),
            ]),
          ),

          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WORKER DETAIL BOTTOM SHEET
// ─────────────────────────────────────────────────────────────────────────────
class _WorkerDetailSheet extends StatefulWidget {
  final Map<String, dynamic> worker;
  final Function(String, {Map<String, dynamic>? data}) onNavigate;

  const _WorkerDetailSheet({
    required this.worker,
    required this.onNavigate,
  });

  @override
  State<_WorkerDetailSheet> createState() => _WorkerDetailSheetState();
}

class _WorkerDetailSheetState extends State<_WorkerDetailSheet> {
  bool _contacting = false;

  Future<void> _startChat(BuildContext ctx) async {
    setState(() => _contacting = true);
    try {
      final restaurantId = FirebaseAuth.instance.currentUser?.uid ?? '';
      final snap = await FirebaseFirestore.instance
          .collection('restaurants')
          .doc(restaurantId)
          .get();
      final snapData = snap.data();
      final restaurantName = snapData?['restaurantName'] as String? ??
          snapData?['name'] as String? ??
          'Restaurant';
      final svc = MessagingService();
      final convId = await svc.getOrCreateConversation(
        widget.worker['id'] as String,
        widget.worker['name'] as String? ?? 'Worker',
        restaurantId,
        restaurantName,
      );
      if (!mounted) return;
      Navigator.pop(ctx);
      widget.onNavigate('chat', data: {
        'conversationId': convId,
        'workerName': widget.worker['name'] as String? ?? 'Worker',
        'workerAvatar': ((widget.worker['name'] as String?) ?? 'W').isNotEmpty
            ? ((widget.worker['name'] as String)[0].toUpperCase())
            : 'W',
      });
    } catch (e) {
      debugPrint('_WorkerDetailSheet._startChat error: \$e');
      if (mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
              content: Text('Could not open chat: \$e'),
              backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _contacting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final worker = widget.worker;
    final String name = worker['name'] ?? 'Unknown';
    final String role = worker['role'] ?? 'Worker';
    final double rating = (worker['rating'] as double?) ?? 0.0;
    final double? dist = worker['distance'] as double?;
    final int totalJobs = worker['totalJobs'] ?? 0;
    final double hourlyRate = (worker['hourlyRate'] as double?) ?? 0.0;
    final List skills = worker['skills'] ?? [];
    final String? photoUrl = worker['photoUrl'] as String?;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),

            // Header
            Row(children: [
              CircleAvatar(
                radius: 32,
                backgroundImage:
                    photoUrl != null ? NetworkImage(photoUrl) : null,
                backgroundColor: AppTheme.primary.withValues(alpha: 0.2),
                child: photoUrl == null
                    ? Text(name[0].toUpperCase(),
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primary))
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87)),
                    const SizedBox(height: 4),
                    Text(role,
                        style: const TextStyle(
                            color: Colors.black45, fontSize: 14)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(10)),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle, size: 8, color: Colors.green),
                          SizedBox(width: 4),
                          Text('Available',
                              style: TextStyle(
                                  color: Colors.green,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 20),

            // Stats
            Row(children: [
              const Icon(Icons.star, color: Colors.amber, size: 18),
              const SizedBox(width: 4),
              Text(
                  '${rating.toStringAsFixed(1)} ($totalJobs shift${totalJobs == 1 ? '' : 's'})',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15)),
              if (dist != null) ...[
                const SizedBox(width: 20),
                const Icon(Icons.location_on, color: Colors.grey, size: 18),
                const SizedBox(width: 4),
                Text('${dist.toStringAsFixed(1)} km away',
                    style: const TextStyle(fontSize: 14)),
              ],
            ]),

            if (hourlyRate > 0) ...[
              const SizedBox(height: 12),
              Row(children: [
                const Icon(Icons.attach_money, color: Colors.green, size: 18),
                const SizedBox(width: 4),
                Text('\$${hourlyRate.toStringAsFixed(0)}/hr',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: Colors.green)),
              ]),
            ],

            if (skills.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text('Skills',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.black87)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: skills.map((s) {
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: AppTheme.primary.withValues(alpha: 0.3)),
                    ),
                    child: Text(s.toString(),
                        style: const TextStyle(
                            color: AppTheme.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500)),
                  );
                }).toList(),
              ),
            ],

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _contacting ? null : () => _startChat(context),
                icon: _contacting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.message, color: Colors.white),
                label: Text(
                  _contacting ? 'Opening chat…' : 'Contact Worker',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  disabledBackgroundColor:
                      AppTheme.primary.withValues(alpha: 0.6),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
