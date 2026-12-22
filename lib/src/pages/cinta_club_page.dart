import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:stickers/src/audio/audio_service.dart';
import 'package:stickers/src/data/load_store.dart';
import 'package:stickers/src/data/sticker_pack.dart';
import 'package:stickers/src/dialogs/create_pack_dialog.dart';
import 'package:stickers/src/globals.dart';
import 'package:stickers/src/data/storage.dart';
import 'package:stickers/src/pages/crop_page.dart';
import 'package:stickers/src/pages/sticker_pack_page.dart';
import 'package:stickers/src/pages/video_crop_page.dart';
import 'package:video_player/video_player.dart';

const _ink = Color(0xFF2B2A33);
const _panel = Color(0xFF3D3B47);
const _cream = Color(0xFFEEE9DC);
const _darkText = Color(0xFF26242E);
const _orange = Color(0xFFFF8A1F);
const _rec = Color(0xFFFF4B3E);
const _bezel = Color(0xFF15141A);
const _blue = Color(0xFF1B2A8F);
const _white = Color(0xFFFFFFFF);

class CintaClubPage extends StatefulWidget {
  const CintaClubPage({super.key});

  @override
  State<CintaClubPage> createState() => _CintaClubPageState();
}

class _CintaClubPageState extends State<CintaClubPage> {
  final ImagePicker _imagePicker = ImagePicker();
  VideoPlayerController? _video;
  String? _mediaPath;
  bool _isPhoto = false;
  String? _audioPath;
  bool _audioPlaying = false;
  bool _vhsEffect = true;
  bool _busy = false;
  double _startSeconds = 0;
  double _durationSeconds = 10;
  String _message = 'Mete una cinta para comenzar';

  @override
  void dispose() {
    _video?.dispose();
    AudioService.stop();
    super.dispose();
  }

  Future<void> _pickVideo() async {
    final picked = await _imagePicker.pickVideo(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    await _setVideo(picked.path);
  }

  Future<void> _setVideo(String path) async {
    setState(() {
      _busy = true;
      _message = 'Cargando cinta…';
      _mediaPath = path;
      _isPhoto = false;
    });
    await _video?.dispose();
    final controller = VideoPlayerController.file(File(path));
    try {
      await controller.initialize();
      await controller.setLooping(true);
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _video = controller;
        _durationSeconds = controller.value.duration.inMilliseconds / 1000;
        if (_durationSeconds > 60) _durationSeconds = 60;
        if (_durationSeconds <= 0) _durationSeconds = 1;
        _startSeconds = 0;
        _message = 'Cinta cargada';
        _busy = false;
      });
    } catch (_) {
      await controller.dispose();
      if (!mounted) return;
      setState(() {
        _busy = false;
        _mediaPath = null;
        _message = 'No se pudo leer este video';
      });
    }
  }

  Future<void> _pickPhoto() async {
    final picked = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    await _video?.dispose();
    setState(() {
      _video = null;
      _mediaPath = picked.path;
      _isPhoto = true;
      _startSeconds = 0;
      _durationSeconds = 3;
      _message = 'Foto cargada';
    });
  }

  Future<void> _pickAudio() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio, allowMultiple: false);
    if (result == null || result.files.isEmpty || result.files.single.path == null || !mounted) return;
    final path = result.files.single.path!;
    try {
      final probe = await AudioService.probeAudio(path);
      if (!probe.hasAudio) {
        if (!mounted) return;
        setState(() => _message = 'Ese archivo no contiene audio compatible');
        return;
      }
      await AudioService.stop();
      if (!mounted) return;
      setState(() {
        _audioPath = path;
        _audioPlaying = false;
        _message = 'Sonido cargado';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _message = 'No se pudo abrir ese sonido');
    }
  }

  Future<void> _toggleAudio() async {
    final path = _audioPath;
    if (path == null) return;
    try {
      if (_audioPlaying) {
        await AudioService.pause();
      } else {
        await AudioService.play(path, loop: false);
      }
      if (mounted) setState(() => _audioPlaying = !_audioPlaying);
    } catch (_) {
      if (mounted) setState(() => _message = 'No se pudo reproducir el sonido');
    }
  }

  Future<void> _toggleVideo() async {
    final controller = _video;
    if (controller == null || !controller.value.isInitialized) return;
    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }
    if (mounted) setState(() {});
  }

  Future<void> _seekBy(int seconds) async {
    final controller = _video;
    if (controller == null || !controller.value.isInitialized) return;
    final next = controller.value.position + Duration(seconds: seconds);
    final max = controller.value.duration;
    await controller.seekTo(next < Duration.zero ? Duration.zero : (next > max ? max : next));
    if (mounted) setState(() {});
  }

  void _openPack(StickerPack pack) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => StickerPackPage(pack, () => setState(() {})),
    )).then((_) {
      if (mounted) setState(() {});
    });
  }

  Future<StickerPack?> _choosePack({required bool animated}) async {
    final available = packs.where((pack) => pack.animated == animated && pack.stickers.length < 30).toList();
    if (available.isEmpty) {
      final created = await showDialog<StickerPack>(
        context: context,
        builder: (_) => CreatePackDialog(packs, initialAnimated: animated),
      );
      if (created != null) await savePacks(packs);
      return created;
    }

    return showDialog<StickerPack>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _panel,
        title: Text(animated ? 'ELIGE UNA VIDEOTECA' : 'ELIGE UNA COLECCIÓN'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final pack in available)
                ListTile(
                  leading: const Icon(Icons.video_library, color: _orange),
                  title: Text(pack.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text('${pack.stickers.length}/30 cintas'),
                  onTap: () => Navigator.of(dialogContext).pop(pack),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final created = await showDialog<StickerPack>(
                context: dialogContext,
                builder: (_) => CreatePackDialog(packs, initialAnimated: animated),
              );
              if (created != null) {
                await savePacks(packs);
                if (dialogContext.mounted) Navigator.of(dialogContext).pop(created);
              }
            },
            child: const Text('NUEVA COLECCIÓN', style: TextStyle(color: _orange)),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('CANCELAR'),
          ),
        ],
      ),
    );
  }

  Future<void> _recordTape() async {
    final path = _mediaPath;
    if (path == null || _busy) return;
    setState(() {
      _busy = true;
      _message = 'Preparando la grabadora…';
    });
    try {
      await AudioService.stop();
      final pack = await _choosePack(animated: !_isPhoto);
      if (!mounted) return;
      if (pack == null) {
        setState(() {
          _busy = false;
          _message = 'Grabación cancelada';
        });
        return;
      }
      final controller = _video;
      if (controller?.value.isPlaying == true) await controller!.pause();
      final args = EditArguments(
        pack: pack,
        index: pack.stickers.length,
        mediaPath: path,
        type: _isPhoto ? StickerMediaType.picture : StickerMediaType.video,
        originalAudioSource: _audioPath,
        autoAttachAudio: _audioPath != null,
        maxInitialClipMs: _isPhoto ? null : (_durationSeconds * 1000).round(),
        initialStartMs: _isPhoto ? null : (_startSeconds * 1000).round(),
        initialDurationMs: _isPhoto ? null : (_durationSeconds * 1000).round(),
      );
      final route = _isPhoto ? CropPage.routeName : VideoCropPage.routeName;
      await Navigator.of(context).pushNamed(route, arguments: args);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _message = 'De vuelta en el estudio';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _message = 'No se pudo iniciar la grabación';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al abrir el editor: $error')),
      );
    }
  }

  String _fileName(String path) => path.split(Platform.pathSeparator).last;

  @override
  Widget build(BuildContext context) {
    final controller = _video;
    final mediaReady = _mediaPath != null;
    final maxDuration = controller?.value.isInitialized == true
        ? controller!.value.duration.inSeconds.clamp(1, 60).toDouble()
        : 60.0;

    return Theme(
      data: Theme.of(context).copyWith(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _ink,
        colorScheme: const ColorScheme.dark(
          primary: _orange,
          secondary: _orange,
          surface: _panel,
          onSurface: _cream,
          onPrimary: _darkText,
        ),
        textTheme: GoogleFonts.vt323TextTheme(Theme.of(context).textTheme).apply(
          bodyColor: _cream,
          displayColor: _cream,
        ),
      ),
      child: Scaffold(
        backgroundColor: _ink,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 28),
                children: [
                  Transform.rotate(
                    angle: -0.025,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
                        decoration: BoxDecoration(
                          color: _cream,
                          borderRadius: BorderRadius.circular(3),
                          boxShadow: const [BoxShadow(color: _bezel, offset: Offset(2, 3), blurRadius: 0)],
                        ),
                        child: Text(
                          'CINTA CLUB',
                          style: GoogleFonts.caveat(
                            color: _darkText,
                            fontSize: 34,
                            fontWeight: FontWeight.w700,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 17),
                  _VhsDeck(
                    controller: controller,
                    mediaPath: _mediaPath,
                    isPhoto: _isPhoto,
                    busy: _busy,
                    showScanlines: _vhsEffect,
                    onTapLoad: _pickVideo,
                  ),
                  const SizedBox(height: 12),
                  _StereoPanel(
                    hasMedia: mediaReady,
                    isPlaying: controller?.value.isPlaying ?? false,
                    audioName: _audioPath == null ? null : _fileName(_audioPath!),
                    audioPlaying: _audioPlaying,
                    onVideo: _pickVideo,
                    onPhoto: _pickPhoto,
                    onPlay: _toggleVideo,
                    onRewind: () => _seekBy(-5),
                    onForward: () => _seekBy(5),
                    onLoadAudio: _pickAudio,
                    onPlayAudio: _toggleAudio,
                    onRemoveAudio: () async {
                      await AudioService.stop();
                      if (mounted) setState(() {
                        _audioPath = null;
                        _audioPlaying = false;
                      });
                    },
                    startSeconds: _startSeconds,
                    durationSeconds: _durationSeconds,
                    maxDuration: maxDuration,
                    onStartChanged: (value) => setState(() => _startSeconds = value),
                    onDurationChanged: (value) => setState(() => _durationSeconds = value),
                    vhsEffect: _vhsEffect,
                    onVhsChanged: (value) => setState(() => _vhsEffect = value),
                  ),
                  const SizedBox(height: 12),
                  _RecordButton(
                    enabled: mediaReady && !_busy,
                    onPressed: _recordTape,
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      '● $_message',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: _orange, fontSize: 18),
                    ),
                  ),
                  const SizedBox(height: 22),
                  _TvRack(
                    packs: packs,
                    onOpenPack: _openPack,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VhsDeck extends StatelessWidget {
  const _VhsDeck({
    required this.controller,
    required this.mediaPath,
    required this.isPhoto,
    required this.busy,
    required this.onTapLoad,
    this.showScanlines = true,
    this.showScanlines = true,
  });

  final VideoPlayerController? controller;
  final String? mediaPath;
  final bool isPhoto;
  final bool busy;
  final bool showScanlines;
  final VoidCallback onTapLoad;
  final bool showScanlines;

  @override
  Widget build(BuildContext context) {
    final ready = mediaPath != null;
    return Transform.rotate(
      angle: 0.004,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: _panel,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _bezel, width: 3),
          boxShadow: const [
            BoxShadow(color: _bezel, offset: Offset(0, 6), blurRadius: 0),
            BoxShadow(color: Color(0x44000000), offset: Offset(2, 8), blurRadius: 8),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: const [
                Text('CINTA CLUB  •  VIDEO DECK', style: TextStyle(color: _cream, fontSize: 16, letterSpacing: 1)),
                Spacer(),
                Text('STEREO', style: TextStyle(color: _orange, fontSize: 15)),
              ],
            ),
            const SizedBox(height: 8),
            AspectRatio(
              aspectRatio: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: _bezel,
                  border: Border.all(color: const Color(0xFF08080B), width: 4),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(5),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (ready && isPhoto)
                        Image.file(File(mediaPath!), fit: BoxFit.cover)
                      else if (ready && controller?.value.isInitialized == true)
                        FittedBox(
                          fit: BoxFit.cover,
                          child: SizedBox(
                            width: controller!.value.size.width,
                            height: controller.value.size.height,
                            child: VideoPlayer(controller),
                          ),
                        )
                      else
                        const ColoredBox(
                          color: _blue,
                          child: Center(
                            child: Text('SIN CINTA', style: TextStyle(color: _white, fontSize: 38, fontFamily: 'VT323')),
                          ),
                        ),
                      if (showScanlines) const Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _ScanlinePainter()))),
                      Positioned(
                        left: 10,
                        top: 9,
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: _rec, borderRadius: BorderRadius.circular(2)),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            child: Text('● REC', style: TextStyle(color: _white, fontSize: 18, shadows: [Shadow(color: Colors.black, offset: Offset(1, 1))])),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 9,
                        bottom: 7,
                        child: Text(
                          ready ? 'PLAY  •  SP' : '22 DIC 1996',
                          style: const TextStyle(color: _orange, fontSize: 15, shadows: [Shadow(color: Colors.black, offset: Offset(1, 1))]),
                        ),
                      ),
                      if (busy)
                        const ColoredBox(
                          color: Color(0x99000000),
                          child: Center(child: CircularProgressIndicator(color: _orange)),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _TinyIndicator(label: 'POWER', active: true),
                const Spacer(),
                _TinyIndicator(label: 'TAPE', active: ready),
                const SizedBox(width: 12),
                _TinyIndicator(label: 'REC', active: false, red: true),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Cargar video',
                  visualDensity: VisualDensity.compact,
                  onPressed: onTapLoad,
                  icon: const Icon(Icons.eject, color: _cream),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TinyIndicator extends StatelessWidget {
  const _TinyIndicator({required this.label, required this.active, this.red = false});
  final String label;
  final bool active;
  final bool red;

  @override
  Widget build(BuildContext context) {
    final color = red ? _rec : _orange;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: active ? color : _bezel,
            shape: BoxShape.circle,
            boxShadow: active ? [BoxShadow(color: color.withOpacity(.5), blurRadius: 4)] : null,
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: _cream, fontSize: 13)),
      ],
    );
  }
}

class _StereoPanel extends StatelessWidget {
  const _StereoPanel({
    required this.hasMedia,
    required this.isPlaying,
    required this.audioName,
    required this.audioPlaying,
    required this.onVideo,
    required this.onPhoto,
    required this.onPlay,
    required this.onRewind,
    required this.onForward,
    required this.onLoadAudio,
    required this.onPlayAudio,
    required this.onRemoveAudio,
    required this.startSeconds,
    required this.durationSeconds,
    required this.maxDuration,
    required this.onStartChanged,
    required this.onDurationChanged,
    required this.vhsEffect,
    required this.onVhsChanged,
  });

  final bool hasMedia;
  final bool isPlaying;
  final String? audioName;
  final bool audioPlaying;
  final VoidCallback onVideo, onPhoto, onPlay, onRewind, onForward, onLoadAudio, onPlayAudio, onRemoveAudio;
  final double startSeconds, durationSeconds, maxDuration;
  final ValueChanged<double> onStartChanged, onDurationChanged;
  final bool vhsEffect;
  final ValueChanged<bool> onVhsChanged;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.003,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
        decoration: BoxDecoration(
          color: _panel,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _bezel, width: 2),
          boxShadow: const [BoxShadow(color: _bezel, offset: Offset(0, 5), blurRadius: 0)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: const [
                Text('STEREO CASSETTE', style: TextStyle(color: _cream, fontSize: 19, letterSpacing: 1)),
                Spacer(),
                Text('90 MIN', style: TextStyle(color: _orange, fontSize: 15)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _DeckButton(icon: Icons.video_library, label: 'VIDEO', onPressed: onVideo)),
                const SizedBox(width: 7),
                Expanded(child: _DeckButton(icon: Icons.photo_camera, label: 'FOTO', onPressed: onPhoto)),
                const SizedBox(width: 7),
                Expanded(child: _DeckButton(icon: isPlaying ? Icons.pause : Icons.play_arrow, label: 'PLAY', onPressed: hasMedia ? onPlay : null, primary: true)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _DeckButton(icon: Icons.fast_rewind, label: 'REW', onPressed: hasMedia ? onRewind : null, compact: true)),
                const SizedBox(width: 8),
                Expanded(child: _DeckButton(icon: Icons.fast_forward, label: 'FF', onPressed: hasMedia ? onForward : null, compact: true)),
              ],
            ),
            const SizedBox(height: 13),
            _SliderRow(label: 'INICIO', value: startSeconds, max: maxDuration, suffix: 's', onChanged: onStartChanged),
            _SliderRow(label: 'DURACIÓN', value: durationSeconds.clamp(1, maxDuration).toDouble(), max: maxDuration, suffix: 's', onChanged: onDurationChanged),
            const SizedBox(height: 9),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _bezel,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF09090D), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('SONIDO  /  TU CASETE', style: TextStyle(color: _orange, fontSize: 17)),
                  const SizedBox(height: 5),
                  if (audioName == null) ...[
                    const Text('SIN CASETE  ·  Carga tu propio sonido', style: TextStyle(color: _cream, fontSize: 17)),
                    const SizedBox(height: 7),
                    _DeckButton(icon: Icons.file_upload_outlined, label: 'CARGAR SONIDO', onPressed: onLoadAudio, primary: true),
                  ] else ...[
                    Row(
                      children: [
                        const Icon(Icons.audiotrack, color: _orange, size: 19),
                        const SizedBox(width: 6),
                        Expanded(child: Text(audioName!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _cream, fontSize: 17))),
                        IconButton(onPressed: onPlayAudio, icon: Icon(audioPlaying ? Icons.pause : Icons.play_arrow, color: _orange)),
                        IconButton(onPressed: onRemoveAudio, icon: const Icon(Icons.close, color: _cream)),
                      ],
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(onPressed: onLoadAudio, child: const Text('CAMBIAR SONIDO', style: TextStyle(color: _orange))),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              activeColor: _orange,
              title: const Text('Grabar efecto VHS en el sticker', style: TextStyle(color: _cream, fontSize: 17)),
              value: vhsEffect,
              onChanged: onVhsChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _DeckButton extends StatelessWidget {
  const _DeckButton({required this.icon, required this.label, required this.onPressed, this.primary = false, this.compact = false});
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool primary, compact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: onPressed == null ? _bezel.withOpacity(.55) : (primary ? _orange : _panel),
      borderRadius: BorderRadius.circular(5),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(5),
        child: Container(
          constraints: BoxConstraints(minHeight: compact ? 38 : 54),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: _bezel, width: 1.5),
            boxShadow: onPressed == null ? null : const [BoxShadow(color: _bezel, offset: Offset(0, 3), blurRadius: 0)],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: compact ? 18 : 20, color: primary ? _darkText : _cream),
              const SizedBox(width: 3),
              Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.clip, style: TextStyle(color: primary ? _darkText : _cream, fontSize: 16))),
            ],
          ),
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({required this.label, required this.value, required this.max, required this.suffix, required this.onChanged});
  final String label, suffix;
  final double value, max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final safeMax = max < 1 ? 1.0 : max;
    return Row(
      children: [
        SizedBox(width: 70, child: Text(label, style: const TextStyle(color: _cream, fontSize: 16))),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: _orange,
              inactiveTrackColor: _bezel,
              thumbColor: _cream,
              overlayColor: _orange.withOpacity(.15),
              trackHeight: 3,
            ),
            child: Slider(value: value.clamp(0, safeMax).toDouble(), min: 0, max: safeMax, onChanged: onChanged),
          ),
        ),
        SizedBox(width: 48, child: Text('${value.toStringAsFixed(1)}$suffix', textAlign: TextAlign.end, style: const TextStyle(color: _orange, fontSize: 16))),
      ],
    );
  }
}

class _RecordButton extends StatelessWidget {
  const _RecordButton({required this.enabled, required this.onPressed});
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: enabled ? _rec : _rec.withOpacity(.35),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _bezel, width: 2),
            boxShadow: const [BoxShadow(color: _bezel, offset: Offset(0, 5), blurRadius: 0)],
          ),
          child: const Center(
            child: Text('● GRABAR CINTA', style: TextStyle(color: _white, fontSize: 24, letterSpacing: 1)),
          ),
        ),
      ),
    );
  }
}

class _TvRack extends StatelessWidget {
  const _TvRack({required this.packs, required this.onOpenPack});
  final List<StickerPack> packs;
  final ValueChanged<StickerPack> onOpenPack;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.002,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 11, 10, 14),
        decoration: BoxDecoration(
          color: _panel,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(10), bottom: Radius.circular(4)),
          border: Border.all(color: _bezel, width: 3),
          boxShadow: const [BoxShadow(color: _bezel, offset: Offset(0, 6), blurRadius: 0)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: const [
                Text('VIDEOTECA', style: TextStyle(color: _cream, fontSize: 22, letterSpacing: 1)),
                Spacer(),
                Text('TV RACK 2002', style: TextStyle(color: _orange, fontSize: 14)),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              height: 5,
              decoration: BoxDecoration(color: _bezel, borderRadius: BorderRadius.circular(2)),
            ),
            if (packs.isEmpty)
              Container(
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
                decoration: const BoxDecoration(
                  color: _bezel,
                  border: Border(bottom: BorderSide(color: Color(0xFF09090D), width: 5)),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.video_library_outlined, color: _orange, size: 28),
                    SizedBox(height: 5),
                    Text('ESTANTE VACÍA', style: TextStyle(color: _cream, fontSize: 19)),
                    Text('Tus cintas grabadas van aquí', style: TextStyle(color: _cream, fontSize: 16)),
                  ],
                ),
              )
            else
              ...packs.map((pack) => _RackCassette(pack: pack, onTap: () => onOpenPack(pack))),
            const SizedBox(height: 7),
            Container(height: 7, decoration: BoxDecoration(color: _bezel, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 5),
            const Align(
              alignment: Alignment.centerRight,
              child: Text('CINTA CLUB  •  MUEBLE 01', style: TextStyle(color: _cream, fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }
}

class _RackCassette extends StatelessWidget {
  const _RackCassette({required this.pack, required this.onTap});
  final StickerPack pack;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tilt = (pack.title.length % 3 - 1) * 0.012;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 3),
      child: Transform.rotate(
        angle: tilt,
        child: Material(
          color: const Color(0xFF26242E),
          borderRadius: BorderRadius.circular(5),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(5),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: _bezel, width: 2),
                boxShadow: const [BoxShadow(color: _bezel, offset: Offset(0, 3), blurRadius: 0)],
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 27,
                    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(3), border: Border.all(color: _bezel)),
                    child: const Center(child: Icon(Icons.album, color: _orange, size: 17)),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(pack.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _cream, fontSize: 18)),
                        Text('${pack.stickers.length} REC  •  ${pack.animated ? 'VIDEO' : 'FOTO'}', style: const TextStyle(color: _orange, fontSize: 14)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: _cream),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  const _ScanlinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x1A000000);
    for (double y = 0; y < size.height; y += 4) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
