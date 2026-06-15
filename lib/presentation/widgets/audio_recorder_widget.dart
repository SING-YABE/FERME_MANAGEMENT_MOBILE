import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../../core/theme/app_theme.dart';

/// Widget d'enregistrement audio optionnel.
///
/// Affiche un bouton micro. Appui long → enregistrement.
/// Relâcher → arrêt. Callback [onRecorded] retourne le fichier .m4a.
/// [onCleared] appelé si l'utilisateur supprime l'audio enregistré.
class AudioRecorderWidget extends StatefulWidget {
  final void Function(File audioFile) onRecorded;
  final VoidCallback? onCleared;
  final String hint;

  const AudioRecorderWidget({
    super.key,
    required this.onRecorded,
    this.onCleared,
    this.hint = 'Appuyer pour enregistrer un message vocal (optionnel)',
  });

  @override
  State<AudioRecorderWidget> createState() => _AudioRecorderWidgetState();
}

class _AudioRecorderWidgetState extends State<AudioRecorderWidget> {
  final _recorder = AudioRecorder();
  bool _recording = false;
  File? _recorded;
  String? _path;

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Permission micro requise'),
          backgroundColor: Colors.orange,
        ));
      }
      return;
    }
    final dir = await getTemporaryDirectory();
    _path = '${dir.path}/task_audio_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: _path!);
    setState(() => _recording = true);
  }

  Future<void> _stopRecording() async {
    await _recorder.stop();
    setState(() {
      _recording = false;
      if (_path != null) {
        _recorded = File(_path!);
        widget.onRecorded(_recorded!);
      }
    });
  }

  void _clear() {
    setState(() { _recorded = null; _path = null; });
    widget.onCleared?.call();
  }

  @override
  Widget build(BuildContext context) {
    // Audio déjà enregistré
    if (_recorded != null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: FarmColors.primaryGreen.withOpacity(.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: FarmColors.primaryGreen.withOpacity(.3)),
        ),
        child: Row(children: [
          const Icon(Icons.mic, color: FarmColors.primaryGreen, size: 20),
          const SizedBox(width: 10),
          const Expanded(
            child: Text('Audio enregistré ✓',
              style: TextStyle(fontWeight: FontWeight.w600, color: FarmColors.primaryGreen, fontSize: 13)),
          ),
          GestureDetector(
            onTap: _clear,
            child: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
          ),
        ]),
      );
    }

    // Bouton enregistrement — tap pour démarrer, re-tap pour arrêter
    return GestureDetector(
      onTap: _recording ? _stopRecording : _startRecording,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: _recording ? Colors.red.withOpacity(.1) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _recording ? Colors.red : Colors.grey.shade300,
            width: _recording ? 2 : 1,
          ),
        ),
        child: Row(children: [
          Icon(
            _recording ? Icons.fiber_manual_record : Icons.mic_none,
            color: _recording ? Colors.red : Colors.grey.shade600,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(
            _recording ? 'Enregistrement… relâchez pour terminer' : widget.hint,
            style: TextStyle(
              fontSize: 12,
              color: _recording ? Colors.red : Colors.grey.shade600,
              fontWeight: _recording ? FontWeight.w600 : FontWeight.normal,
            ),
          )),
          if (_recording)
            const SizedBox(
              width: 16, height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.red),
            ),
        ]),
      ),
    );
  }
}
