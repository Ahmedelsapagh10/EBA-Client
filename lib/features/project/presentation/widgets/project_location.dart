import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';

final _coordTokenPattern = RegExp(
  r'([+-]?\d+(?:\.\d+)?)\s*°?\s*([NSEW])?',
  caseSensitive: false,
);

LatLng? parseProjectLatLng(String? raw) {
  final text = raw?.trim();
  if (text == null || text.isEmpty) return null;
  final matches = _coordTokenPattern.allMatches(text).toList();
  if (matches.length < 2) return null;

  var lat = double.tryParse(matches[0].group(1) ?? '');
  var lng = double.tryParse(matches[1].group(1) ?? '');
  if (lat == null || lng == null) return null;

  final latHemisphere = matches[0].group(2)?.toUpperCase();
  final lngHemisphere = matches[1].group(2)?.toUpperCase();
  if (latHemisphere == 'S') lat = -lat.abs();
  if (lngHemisphere == 'W') lng = -lng.abs();

  if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return null;
  if (lat == 0 && lng == 0) return null;
  return LatLng(lat, lng);
}

class ProjectLocation extends StatefulWidget {
  const ProjectLocation({required this.coordinates, this.address, super.key});

  final String? coordinates;
  final String? address;

  @override
  State<ProjectLocation> createState() => _ProjectLocationState();
}

class _ProjectLocationState extends State<ProjectLocation> {
  late final MapController _controller;

  @override
  void initState() {
    super.initState();
    _controller = MapController();
  }

  @override
  void didUpdateWidget(covariant ProjectLocation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.coordinates != widget.coordinates) {
      final next = parseProjectLatLng(widget.coordinates);
      if (next != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _controller.move(next, 15.5);
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openExternalMap(LatLng point) async {
    final uri = Uri.parse(
      'https://www.openstreetmap.org/?mlat=${point.latitude}&mlon=${point.longitude}#map=16/${point.latitude}/${point.longitude}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _zoomBy(double delta) {
    final camera = _controller.camera;
    final nextZoom = (camera.zoom + delta).clamp(4.0, 18.0);
    _controller.move(camera.center, nextZoom);
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final point = parseProjectLatLng(widget.coordinates);
    if (point == null) {
      return _PendingLocationCard(address: widget.address);
    }

    final formattedCoords =
        '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';

    return Container(
      height: 210,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Semantics(
            label: 'requested_location_preview'.tr(),
            child: FlutterMap(
              mapController: _controller,
              options: MapOptions(
                initialCenter: point,
                initialZoom: 15.5,
                minZoom: 4,
                maxZoom: 18,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.eba.client',
                  evictErrorTileStrategy:
                      EvictErrorTileStrategy.notVisibleRespectMargin,
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: point,
                      width: 44,
                      height: 44,
                      alignment: Alignment.topCenter,
                      child: const _PropertyPin(),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PositionedDirectional(
            top: 10,
            end: 10,
            child: Material(
              color: colors.surface.withValues(alpha: 0.94),
              elevation: 1,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => _openExternalMap(point),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 5,
                    children: [
                      const Icon(
                        Icons.open_in_new_rounded,
                        size: 14,
                        color: AppColors.primary49,
                      ),
                      Text(
                        'open_in_maps'.tr(),
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary49,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            bottom: 10,
            end: 10,
            child: Column(
              spacing: 6,
              children: [
                _MapControlButton(
                  icon: Icons.add,
                  onTap: () => _zoomBy(1),
                  colors: colors,
                ),
                _MapControlButton(
                  icon: Icons.remove,
                  onTap: () => _zoomBy(-1),
                  colors: colors,
                ),
                _MapControlButton(
                  icon: Icons.my_location_rounded,
                  onTap: () => _controller.move(point, 15.5),
                  colors: colors,
                ),
              ],
            ),
          ),
          PositionedDirectional(
            bottom: 10,
            start: 10,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formattedCoords,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      '© OpenStreetMap',
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontSize: 9.5,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PropertyPin extends StatelessWidget {
  const _PropertyPin();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.secondPrimary.withValues(alpha: 0.22),
          ),
        ),
        const Icon(Icons.location_on, size: 32, color: AppColors.primary49),
      ],
    );
  }
}

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({
    required this.icon,
    required this.onTap,
    required this.colors,
  });

  final IconData icon;
  final VoidCallback onTap;
  final dynamic colors;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colors.surface.withValues(alpha: 0.94),
      elevation: 1,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: SizedBox(
          width: 30,
          height: 30,
          child: Icon(icon, size: 17, color: colors.textPrimary),
        ),
      ),
    );
  }
}

class _PendingLocationCard extends StatelessWidget {
  const _PendingLocationCard({this.address});

  final String? address;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final label = address?.trim();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.borderColor.withValues(alpha: .65)),
      ),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.map_outlined,
              size: 22,
              color: AppColors.primary,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                if (label != null && label.isNotEmpty)
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                Text(
                  'location_pending'.tr(),
                  style: TextStyle(fontSize: 12.5, color: colors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
