import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:panorama_viewer/panorama_viewer.dart';

import '../../../../core/utils/app_colors.dart';
import '../../data/model/inspection.dart';
import 'tour_panorama_overlays.dart';

class TourPanoramaView extends StatefulWidget {
  const TourPanoramaView({
    required this.scene,
    required this.room,
    required this.data,
    required this.pinnedNotes,
    required this.targetYaw,
    required this.targetPitch,
    required this.cameraRevision,
    required this.onConnection,
    required this.onPin,
    this.focus,
    this.isFullscreen = false,
    this.edgeToEdge = true,
    this.onToggleFullscreen,
    this.onInteractionChanged,
    super.key,
  });

  final TourSceneImage scene;
  final Room room;
  final Inspection data;
  final List<Observation> pinnedNotes;
  final Observation? focus;
  final double targetYaw;
  final double targetPitch;
  final int cameraRevision;
  final ValueChanged<TourConnection> onConnection;
  final ValueChanged<Observation> onPin;
  final bool isFullscreen;
  final bool edgeToEdge;
  final VoidCallback? onToggleFullscreen;
  final ValueChanged<bool>? onInteractionChanged;

  @override
  State<TourPanoramaView> createState() => _TourPanoramaViewState();
}

class _TourPanoramaViewState extends State<TourPanoramaView> {
  final PanoramaController _controller = PanoramaController();
  late double _currentYaw = widget.targetYaw;
  late double _currentPitch = widget.targetPitch;
  bool _gyroEnabled = false;
  bool _loading = true;
  bool _failed = false;
  bool _showHint = true;
  int _retryAttempt = 0;
  Timer? _hintTimer;
  ImageStream? _probeStream;
  ImageStreamListener? _probeListener;

  @override
  void initState() {
    super.initState();
    _startHintTimer();
    _probeImage(widget.scene.imageUrl);
  }

  @override
  void didUpdateWidget(TourPanoramaView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scene.imageUrl != widget.scene.imageUrl) {
      _probeImage(widget.scene.imageUrl);
    }
    if (oldWidget.cameraRevision != widget.cameraRevision ||
        oldWidget.scene.imageId != widget.scene.imageId) {
      _currentYaw = widget.targetYaw;
      _currentPitch = widget.targetPitch;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _controller.setView(
          widget.targetPitch.clamp(-85.0, 85.0),
          _normalizeYaw(widget.targetYaw),
        );
      });
    }
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _detachProbe();
    _controller.dispose();
    super.dispose();
  }

  void _startHintTimer() {
    _hintTimer?.cancel();
    _hintTimer = Timer(const Duration(milliseconds: 3500), () {
      if (mounted && _showHint) setState(() => _showHint = false);
    });
  }

  void _detachProbe() {
    if (_probeStream != null && _probeListener != null) {
      _probeStream!.removeListener(_probeListener!);
    }
    _probeStream = null;
    _probeListener = null;
  }

  void _probeImage(String url) {
    _detachProbe();
    if (mounted) {
      setState(() {
        _loading = true;
        _failed = false;
      });
    }
    final provider = CachedNetworkImageProvider(url);
    final stream = provider.resolve(const ImageConfiguration());
    final listener = ImageStreamListener(
      (_, _) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _failed = false;
        });
        _precacheNeighbors();
      },
      onError: (_, _) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _failed = true;
        });
      },
    );
    _probeStream = stream;
    _probeListener = listener;
    stream.addListener(listener);
  }

  void _precacheNeighbors() {
    final urls = <String>{};
    for (final conn in [
      ...widget.scene.entrances,
      ...widget.scene.reachedFrom,
    ]) {
      final targetId = conn.sourceImageId == widget.scene.imageId
          ? conn.targetImageId
          : conn.sourceImageId;
      final neighbor = widget.data.sceneImageById(targetId);
      if (neighbor != null && neighbor.imageUrl != widget.scene.imageUrl) {
        urls.add(neighbor.imageUrl);
      }
      if (urls.length >= 4) break;
    }
    for (final url in urls) {
      precacheImage(CachedNetworkImageProvider(url), context).ignore();
    }
  }

  void _rotateStep(double deltaYaw) {
    if (_showHint) setState(() => _showHint = false);
    final nextYaw = _normalizeYaw(_currentYaw + deltaYaw);
    _currentYaw = nextYaw;
    _controller.setView(_currentPitch.clamp(-85.0, 85.0), nextYaw);
  }

  void _resetView() {
    final view = widget.scene.defaultView;
    _currentYaw = view.yaw;
    _currentPitch = view.pitch;
    _controller.setView(view.pitch.clamp(-85.0, 85.0), _normalizeYaw(view.yaw));
    _controller.setZoom(1.0);
  }

  double _normalizeYaw(double yaw) {
    var v = yaw % 360;
    if (v > 180) v -= 360;
    if (v < -180) v += 360;
    return v;
  }

  List<Hotspot> _buildHotspots() {
    final hotspots = <Hotspot>[];

    for (final conn in widget.scene.entrances) {
      final targetRoom = widget.data.bySpaceUid[conn.targetSpaceUid];
      final diffFloor =
          conn.isSpaceEntrance &&
          targetRoom != null &&
          targetRoom.floorId != widget.room.floorId;
      final label = conn.targetLabel.isNotEmpty
          ? conn.targetLabel
          : (targetRoom?.name ?? widget.room.name);
      hotspots.add(
        Hotspot(
          name: 'conn_${conn.connectionId}',
          latitude: conn.hotspot.pitch.clamp(-85.0, 85.0),
          longitude: _normalizeYaw(conn.hotspot.yaw),
          width: conn.isSpaceEntrance ? 156 : 52,
          height: conn.isSpaceEntrance ? 58 : 52,
          widget: conn.isSpaceEntrance
              ? TourEntranceHotspot(
                  label: label,
                  differentFloor: diffFloor,
                  onTap: () => widget.onConnection(conn),
                )
              : TourStepHotspot(onTap: () => widget.onConnection(conn)),
        ),
      );
    }

    for (final note in widget.pinnedNotes) {
      final point = note.point360;
      if (point == null) continue;
      final focused = note == widget.focus;
      hotspots.add(
        Hotspot(
          name: 'note_${note.code}',
          latitude: point.pitch.clamp(-85.0, 85.0),
          longitude: _normalizeYaw(point.yaw),
          orgin: const Offset(0.5, 0.85),
          width: 56,
          height: 58,
          widget: TourNotePin(
            note: note,
            focused: focused,
            onTap: () => widget.onPin(note),
          ),
        ),
      );
    }

    return hotspots;
  }

  @override
  Widget build(BuildContext context) {
    final imageProvider = CachedNetworkImageProvider(
      widget.scene.imageUrl,
      cacheKey: '${widget.scene.imageUrl}#$_retryAttempt',
    );
    return Listener(
      onPointerDown: (_) {
        if (_showHint) setState(() => _showHint = false);
        widget.onInteractionChanged?.call(true);
      },
      onPointerUp: (_) => widget.onInteractionChanged?.call(false),
      onPointerCancel: (_) => widget.onInteractionChanged?.call(false),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          widget.isFullscreen || widget.edgeToEdge ? 0 : 18,
        ),
        child: ColoredBox(
          color: const Color(0xFF10203A),
          child: Stack(
            fit: StackFit.expand,
            children: [
              PanoramaViewer(
                panoramaController: _controller,
                latitude: widget.targetPitch.clamp(-85.0, 85.0),
                longitude: _normalizeYaw(widget.targetYaw),
                minZoom: 1.0,
                maxZoom: 3.5,
                sensorControl: _gyroEnabled
                    ? SensorControl.orientation
                    : SensorControl.none,
                onViewChanged: (longitude, latitude, _) {
                  if (!mounted) return;
                  if ((longitude - _currentYaw).abs() >= 1 ||
                      (latitude - _currentPitch).abs() >= 1) {
                    setState(() {
                      _currentYaw = longitude;
                      _currentPitch = latitude;
                    });
                  }
                },
                onImageLoad: () {
                  if (mounted && _loading) setState(() => _loading = false);
                },
                hotspots: _buildHotspots(),
                child: Image(image: imageProvider, fit: BoxFit.cover),
              ),
              if (_loading)
                const ColoredBox(
                  color: Color(0x6610203A),
                  child: Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),
              if (_failed)
                ColoredBox(
                  color: const Color(0xDD10203A),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 10,
                      children: [
                        const Icon(
                          Icons.broken_image_outlined,
                          color: Colors.white70,
                          size: 36,
                        ),
                        Text(
                          'tour_image_failed'.tr(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                        FilledButton.icon(
                          onPressed: () {
                            setState(() => _retryAttempt++);
                            _probeImage(widget.scene.imageUrl);
                          },
                          icon: const Icon(Icons.refresh, size: 16),
                          label: Text('retry'.tr()),
                        ),
                      ],
                    ),
                  ),
                ),
              PositionedDirectional(
                top: 10,
                start: 10,
                child: TourCompassBadge(yawDegrees: _currentYaw),
              ),
              PositionedDirectional(
                top: 10,
                end: 10,
                child: TourPanoramaControls(
                  gyroEnabled: _gyroEnabled,
                  isFullscreen: widget.isFullscreen,
                  onReset: _resetView,
                  onToggleGyro: () =>
                      setState(() => _gyroEnabled = !_gyroEnabled),
                  onToggleFullscreen: widget.onToggleFullscreen,
                ),
              ),
              Positioned(
                left: 10,
                top: 0,
                bottom: 0,
                child: Center(
                  child: TourRotateArrowButton(
                    icon: Icons.keyboard_arrow_left,
                    tooltip: 'tour_rotate_left'.tr(),
                    onPressed: () => _rotateStep(-45),
                  ),
                ),
              ),
              Positioned(
                right: 10,
                top: 0,
                bottom: 0,
                child: Center(
                  child: TourRotateArrowButton(
                    icon: Icons.keyboard_arrow_right,
                    tooltip: 'tour_rotate_right'.tr(),
                    onPressed: () => _rotateStep(45),
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 10,
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _showHint && !_loading && !_failed ? 1 : 0,
                    duration: const Duration(milliseconds: 450),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary49.withValues(alpha: .82),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'rotate_hint'.tr(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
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
