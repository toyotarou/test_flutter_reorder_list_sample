import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

//////////////////////////////////////////////////
//////////////////////////////////////////////////

void main() {
  runApp(const MyApp());
}

//////////////////////////////////////////////////
//////////////////////////////////////////////////

class StationSpot {
  const StationSpot(this.name, this.latLng);

  final String name;

  final LatLng latLng;
}

//////////////////////////////////////////////////
//////////////////////////////////////////////////

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yamanote Polyline Demo',

      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.green),

      home: const YamanoteDemoPage(),
    );
  }
}

//////////////////////////////////////////////////
//////////////////////////////////////////////////

class YamanoteDemoPage extends StatefulWidget {
  const YamanoteDemoPage({super.key});

  @override
  State<YamanoteDemoPage> createState() => _YamanoteDemoPageState();
}

class _YamanoteDemoPageState extends State<YamanoteDemoPage> {
  final List<StationSpot> _stations = <StationSpot>[
    const StationSpot('池袋', LatLng(35.728926, 139.71038)),
    const StationSpot('有楽町', LatLng(35.67489, 139.76355)),
    const StationSpot('渋谷', LatLng(35.65803, 139.70164)),
    const StationSpot('鶯谷', LatLng(35.72034, 139.77855)),
    const StationSpot('品川', LatLng(35.62847, 139.73876)),
    const StationSpot('渋谷', LatLng(35.65803, 139.70164)),
  ];

  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    final LatLng initialCenter = _stations.first.latLng;

    return Scaffold(
      appBar: AppBar(
        title: const Text('池袋→有楽町→渋谷→鶯谷→品川→渋谷（ドラッグで順序変更）'),

        actions: <Widget>[IconButton(tooltip: '初期順に戻す', onPressed: _resetOrder, icon: const Icon(Icons.refresh))],
      ),

      body: Stack(
        children: <Widget>[
          FlutterMap(
            mapController: _mapController,

            options: MapOptions(initialCenter: initialCenter, initialZoom: 12.5),

            children: <Widget>[
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',

                userAgentPackageName: 'com.example.yamanote_polyline_demo',
              ),

              MarkerLayer(
                markers: _stations.asMap().entries.map((MapEntry<int, StationSpot> entry) {
                  final int idx = entry.key;

                  final StationSpot s = entry.value;

                  return Marker(
                    width: 88,

                    height: 64,

                    point: s.latLng,

                    alignment: Alignment.topCenter,

                    child: _NumberedPin(number: idx + 1, label: s.name),
                  );
                }).toList(),
              ),

              // ignore: always_specify_types
              PolylineLayer(
                polylines: <Polyline<Object>>[
                  // ignore: always_specify_types
                  Polyline(
                    points: _stations.map((StationSpot e) => e.latLng).toList(),

                    strokeWidth: 6.0,

                    color: Colors.greenAccent,
                  ),
                ],
              ),
            ],
          ),

          _ReorderBottomSheet(
            stations: _stations,

            onReorder: (int oldIndex, int newIndex) => _onReorderStations(oldIndex, newIndex),
          ),
        ],
      ),
    );
  }

  void _onReorderStations(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }

      if (oldIndex == 0 || newIndex == 0) {
        return;
      }

      final StationSpot moved = _stations.removeAt(oldIndex);

      _stations.insert(newIndex, moved);
    });

    _fitToPolyline();
  }

  void _fitToPolyline() {
    if (_stations.isEmpty) {
      return;
    }

    final LatLngBounds bounds = LatLngBounds.fromPoints(_stations.map((StationSpot e) => e.latLng).toList());

    _mapController.fitCamera(
      CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.fromLTRB(40, 40, 40, 240), maxZoom: 16),
    );
  }

  void _resetOrder() {
    setState(() {
      _stations
        ..clear()
        ..addAll(const <StationSpot>[
          StationSpot('池袋', LatLng(35.728926, 139.71038)),
          StationSpot('有楽町', LatLng(35.67489, 139.76355)),
          StationSpot('渋谷', LatLng(35.65803, 139.70164)),
          StationSpot('鶯谷', LatLng(35.72034, 139.77855)),
          StationSpot('品川', LatLng(35.62847, 139.73876)),
          StationSpot('渋谷', LatLng(35.65803, 139.70164)),
        ]);
    });

    _fitToPolyline();
  }
}

//////////////////////////////////////////////////
//////////////////////////////////////////////////

class _NumberedPin extends StatelessWidget {
  const _NumberedPin({required this.number, required this.label});

  final int number;

  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,

      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(6),

          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.9),

            borderRadius: BorderRadius.circular(20),

            boxShadow: const <BoxShadow>[BoxShadow(blurRadius: 6, spreadRadius: 1, offset: Offset(0, 2))],
          ),

          child: Text(
            '$number',

            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),

        const SizedBox(height: 2),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),

          decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(6)),
          child: Text(
            label,

            maxLines: 1,

            overflow: TextOverflow.ellipsis,

            style: const TextStyle(color: Colors.white, fontSize: 10),
          ),
        ),
      ],
    );
  }
}

//////////////////////////////////////////////////
//////////////////////////////////////////////////

class _ReorderBottomSheet extends StatelessWidget {
  const _ReorderBottomSheet({required this.stations, required this.onReorder});

  final List<StationSpot> stations;

  final void Function(int oldIndex, int newIndex) onReorder;

  ///
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,

      child: FractionallySizedBox(
        widthFactor: 1,

        heightFactor: 0.35,

        child: Card(
          margin: const EdgeInsets.all(12),

          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 8,

          child: Padding(
            padding: const EdgeInsets.all(8),

            child: ReorderableListView.builder(
              proxyDecorator: (Widget child, int index, Animation<double> animation) {
                final ThemeData theme = Theme.of(context);

                return AnimatedBuilder(
                  animation: animation,

                  builder: (BuildContext context, _) {
                    return Material(
                      elevation: 8 * animation.value,

                      color: Colors.transparent,

                      child: Theme(
                        data: theme.copyWith(
                          textTheme: theme.textTheme.apply(bodyColor: Colors.red, displayColor: Colors.red),
                          listTileTheme: const ListTileThemeData(textColor: Colors.red, iconColor: Colors.red),
                        ),

                        child: child,
                      ),
                    );
                  },
                );
              },

              onReorder: (int oldIndex, int newIndex) {
                if (oldIndex == 0 || newIndex == 0) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('最初のスポットは並べ替えできません。')));

                  return;
                }

                onReorder(oldIndex, newIndex);
              },

              buildDefaultDragHandles: false,

              itemCount: stations.length,

              itemBuilder: (BuildContext context, int index) {
                final StationSpot s = stations[index];

                final bool isLocked = index == 0;

                return ListTile(
                  // ignore: always_specify_types
                  key: ValueKey('station-${s.name}-$index'),

                  leading: isLocked
                      ? const Icon(Icons.lock, color: Colors.grey)
                      : ReorderableDragStartListener(index: index, child: const Icon(Icons.drag_handle)),

                  title: Text('${index + 1}. ${s.name}'),

                  subtitle: Text(
                    'lat: ${s.latLng.latitude.toStringAsFixed(5)}, '
                    'lng: ${s.latLng.longitude.toStringAsFixed(5)}',
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
