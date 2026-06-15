import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../core/theme/app_theme.dart';

/// Widget de lecture audio.
///
/// Accepte une URL distante [audioUrl] (ex: http://10.0.2.2:8080/uploads/taches/audio_task_1.m4a).
/// Affiche Play / Pause / barre de progression.
class AudioPlayerWidget extends StatefulWidget {
  final String audioUrl;
  final String label;
  final Color? color;

  const AudioPlayerWidget({
    super.key,
    required this.audioUrl,
    this.label = 'Écouter les instructions',
    this.color,
  });

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  final _player = AudioPlayer();
  PlayerState _state = PlayerState.stopped;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _player.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => _state = s);
    });
    _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() { _position = Duration.zero; _state = PlayerState.stopped; });
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_state == PlayerState.playing) {
      await _player.pause();
      return;
    }
    setState(() { _loading = true; });
    try {
      // mimeType explicite requis sur Android pour les fichiers .m4a distants
      await _player.play(UrlSource(widget.audioUrl, mimeType: 'audio/mp4'));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Impossible de lire l\'audio : $e'),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? FarmColors.primaryGreen;
    final isPlaying = _state == PlayerState.playing;
    final progress = _duration.inMilliseconds > 0
        ? _position.inMilliseconds / _duration.inMilliseconds
        : 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(.25)),
      ),
      child: Row(children: [
        // Bouton play/pause
        GestureDetector(
          onTap: _loading ? null : _toggle,
          child: Container(
            width: 38, height: 38,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.all(10),
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Icon(isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 22),
          ),
        ),
        const SizedBox(width: 12),
        // Label + barre progression
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.label,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
            const SizedBox(height: 5),
            LinearProgressIndicator(
              value: progress.toDouble(),
              backgroundColor: color.withOpacity(.15),
              color: color,
              minHeight: 3,
              borderRadius: BorderRadius.circular(2),
            ),
          ],
        )),
        const SizedBox(width: 10),
        // Temps
        Text(
          '${_fmt(_position)} / ${_fmt(_duration)}',
          style: TextStyle(fontSize: 11, color: color.withOpacity(.7)),
        ),
      ]),
    );
  }
}
