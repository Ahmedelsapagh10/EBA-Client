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

  static const int maxDecodeWidth = 2560;
  static const int maxDecodeHeight = 1280;

  static ImageProvider imageProvider(String url) => ResizeImage(
    CachedNetworkImageProvider(url),
    width: maxDecodeWidth,
    height: maxDecodeHeight,
    policy: ResizeImagePolicy.fit,
  );

  @override
  State<TourPanoramaView> createState() => _TourPanoramaViewState();
}

class _TourPanoramaViewState extends State<TourPanoramaView> {
  PanoramaController _controller = PanoramaController();
  late ImageProvider _imageProvider;
  late double _currentYaw = widget.targetYaw;
  late double _currentPitch = widget.targetPitch;
  bool _gyroEnabled = false;
  bool _loading = true;
  bool _failed = false;
  bool _showHint = true;
  double? _downloadProgress;
  int _imageRequest = 0;
  Timer? _imageTimeout;
  Timer? _precacheTimer;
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
    final imageChanged = oldWidget.scene.imageUrl != widget.scene.imageUrl;
    if (imageChanged ||
        oldWidget.cameraRevision != widget.cameraRevision ||
        oldWidget.scene.imageId != widget.scene.imageId) {
      _currentYaw = widget.targetYaw;
      _currentPitch = widget.targetPitch;
      if (!imageChanged) {
        final controller = _controller;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !identical(controller, _controller) || _loading) {
            return;
          }
          controller.setView(
            _currentPitch.clamp(-85.0, 85.0),
            _normalizeYaw(_currentYaw),
          );
        });
      }
    }
    if (imageChanged) _probeImage(widget.scene.imageUrl);
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _precacheTimer?.cancel();
    _imageTimeout?.cancel();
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

  void _probeImage(String url, {bool retry = false}) {
    _imageTimeout?.cancel();
    _precacheTimer?.cancel();
    _detachProbe();
    if (_imageRequest != 0) {
      _controller.dispose();
      _controller = PanoramaController();
    }
    final request = ++_imageRequest;
    final provider = _imageProvider = TourPanoramaView.imageProvider(url);
    _loading = true;
    _failed = false;
    _downloadProgress = null;
    _imageTimeout = Timer(
      const Duration(seconds: 30),
      () => _finishImage(request, failed: true),
    );

    if (retry) {
      unawaited(_reloadImage(request, url, provider));
    } else {
      _listenForImage(request, provider);
    }
  }

  Future<void> _reloadImage(
    int request,
    String url,
    ImageProvider provider,
  ) async {
    try {
      await provider.evict();
      await CachedNetworkImage.evictFromCache(url);
    } on Exception {
      _finishImage(request, failed: true);
      return;
    }
    if (mounted && request == _imageRequest && _loading) {
      _listenForImage(request, provider);
    }
  }

  void _listenForImage(int request, ImageProvider provider) {
    final stream = provider.resolve(const ImageConfiguration());
    final listener = ImageStreamListener(
      (image, _) {
        image.dispose();
        _finishImage(request, failed: false);
      },
      onChunk: (event) {
        if (!mounted || request != _imageRequest || !_loading) return;
        final total = event.expectedTotalBytes;
        if (total == null || total <= 0) return;
        final next = (event.cumulativeBytesLoaded / total).clamp(0.0, 1.0);
        if (_downloadProgress != null &&
            (next - _downloadProgress!).abs() < 0.02 &&
            next < 1.0) {
          return;
        }
        setState(() => _downloadProgress = next);
      },
      onError: (_, _) => _finishImage(request, failed: true),
    );
    _probeStream = stream;
    _probeListener = listener;
    stream.addListener(listener);
  }

  void _finishImage(int request, {required bool failed}) {
    // ImageStream may replay a cached frame or error during widget construction.
    scheduleMicrotask(() {
      if (!mounted || request != _imageRequest || !_loading) return;
      _imageTimeout?.cancel();
      if (failed) _detachProbe();
      setState(() {
        _loading = false;
        _failed = failed;
        _downloadProgress = null;
      });
      if (!failed) _scheduleNeighborPrecache(request);
    });
  }

  void _scheduleNeighborPrecache(int request) {
    _precacheTimer?.cancel();
    _precacheTimer = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted || request != _imageRequest) return;
      String? nextUrl;
      for (final conn in [
        ...widget.scene.entrances,
        ...widget.scene.reachedFrom,
      ]) {
        final targetId = conn.sourceImageId == widget.scene.imageId
            ? conn.targetImageId
            : conn.sourceImageId;
        final neighbor = widget.data.sceneImageById(targetId);
        if (neighbor != null && neighbor.imageUrl != widget.scene.imageUrl) {
          nextUrl = neighbor.imageUrl;
          break;
        }
      }
      if (nextUrl == null) return;
      final provider = TourPanoramaView.imageProvider(nextUrl);
      unawaited(
        provider.obtainKey(ImageConfiguration.empty).then((key) {
          if (!mounted || request != _imageRequest) return;
          if (PaintingBinding.instance.imageCache.statusForKey(key).keepAlive) {
            return;
          }
          precacheImage(provider, context, onError: (_, _) {}).ignore();
        }),
      );
    });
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
    final imageRequest = _imageRequest;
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
              if (!_loading && !_failed)
                PanoramaViewer(
                  key: ValueKey(imageRequest),
                  panoramaController: _controller,
                  latitude: _currentPitch.clamp(-85.0, 85.0),
                  longitude: _normalizeYaw(_currentYaw),
                  minZoom: 1.0,
                  maxZoom: 3.5,
                  sensorControl: _gyroEnabled
                      ? SensorControl.orientation
                      : SensorControl.none,
                  onViewChanged: (longitude, latitude, _) {
                    if ((longitude - _currentYaw).abs() < 1 &&
                        (latitude - _currentPitch).abs() < 1) {
                      return;
                    }
                    scheduleMicrotask(() {
                      if (!mounted || imageRequest != _imageRequest) return;
                      setState(() {
                        _currentYaw = longitude;
                        _currentPitch = latitude;
                      });
                    });
                  },
                  hotspots: _buildHotspots(),
                  child: Image(image: _imageProvider, fit: BoxFit.cover),
                ),
              if (_loading)
                ColoredBox(
                  color: const Color(0x6610203A),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 10,
                      children: [
                        SizedBox.square(
                          dimension: 40,
                          child: CircularProgressIndicator(
                            value: _downloadProgress,
                            strokeWidth: 3,
                            color: Colors.white,
                            backgroundColor: Colors.white24,
                          ),
                        ),
                        Text(
                          _downloadProgress != null
                              ? '${(_downloadProgress! * 100).round()}%'
                              : 'tour_loading_scene'.tr(),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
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
                          onPressed: () => setState(
                            () =>
                                _probeImage(widget.scene.imageUrl, retry: true),
                          ),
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
