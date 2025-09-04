import 'dart:async';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/audio_recorder_service.dart';

class AudioRecorderScreen extends StatefulWidget {
  const AudioRecorderScreen({Key? key}) : super(key: key);

  @override
  _AudioRecorderScreenState createState() => _AudioRecorderScreenState();
}

class _AudioRecorderScreenState extends State<AudioRecorderScreen> {
  final AudioRecorderService _recorderService = AudioRecorderService();
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isRecording = false;
  bool _isPlaying = false;
  String? _recordedFilePath;
  Duration? _recordingDuration = Duration.zero;
  Timer? _recordingTimer;

  @override
  void initState() {
    super.initState();
    _initAudioSession();
  }

  Future<void> _initAudioSession() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
  }

  @override
  void dispose() {
    _recorderService.dispose();
    _audioPlayer.dispose();
    _stopRecordingTimer();
    super.dispose();
  }

  void _startRecordingTimer() {
    _stopRecordingTimer();
    _recordingDuration = Duration.zero;
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _recordingDuration = _recordingDuration! + const Duration(seconds: 1);
      });
    });
  }

  void _stopRecordingTimer() {
    _recordingTimer?.cancel();
    _recordingTimer = null;
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  Future<bool> _requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    return status == PermissionStatus.granted;
  }

  Future<void> _startRecording() async {
    final hasPermission = await _requestMicrophonePermission();
    if (!hasPermission) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('マイクの権限が許可されていません')),
        );
      }
      return;
    }

    try {
      await _recorderService.startRecording();
      setState(() {
        _isRecording = true;
        _recordedFilePath = null;
      });
      _startRecordingTimer();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('録音の開始に失敗しました')),
        );
      }
    }
  }

  Future<void> _stopRecording() async {
    final path = await _recorderService.stopRecording();
    _stopRecordingTimer();
    setState(() {
      _isRecording = false;
      _recordedFilePath = path;
    });

    if (mounted && _recordedFilePath != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('録音が完了しました')),
      );
    }
  }

  Future<void> _playRecording() async {
    if (_recordedFilePath == null) return;

    try {
      await _audioPlayer.setFilePath(_recordedFilePath!);
      await _audioPlayer.play();
      setState(() {
        _isPlaying = true;
      });

      _audioPlayer.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          setState(() {
            _isPlaying = false;
          });
        }
      }, onError: (e) {
        setState(() {
          _isPlaying = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('再生に失敗しました')),
          );
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('再生に失敗しました')),
        );
      }
    }
  }

  Future<void> _stopPlaying() async {
    await _audioPlayer.stop();
    setState(() {
      _isPlaying = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('音声録音'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isRecording) ...[
              const Icon(Icons.mic, size: 80, color: Colors.red),
              const SizedBox(height: 20),
              Text(
                '録音中: ${_formatDuration(_recordingDuration ?? Duration.zero)}',
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _stopRecording,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
                child: const Text(
                  '録音を停止',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ] else ...[
              Icon(
                _recordedFilePath != null ? Icons.check_circle : Icons.mic_none,
                size: 80,
                color: _recordedFilePath != null ? Colors.green : Colors.grey,
              ),
              const SizedBox(height: 20),
              Text(
                _recordedFilePath != null ? '録音完了' : '録音する準備ができました',
                style: const TextStyle(fontSize: 20),
              ),
              if (_recordedFilePath != null) ...[
                const SizedBox(height: 10),
                Text(
                  _formatDuration(_recordingDuration ?? Duration.zero),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!_isPlaying)
                      IconButton(
                        icon: const Icon(Icons.play_arrow, size: 40),
                        onPressed: _playRecording,
                        color: Colors.green,
                      )
                    else
                      IconButton(
                        icon: const Icon(Icons.stop, size: 40),
                        onPressed: _stopPlaying,
                        color: Colors.red,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _startRecording,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
                child: Text(
                  _recordedFilePath != null ? '再録音' : '録音を開始',
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ],
            const SizedBox(height: 20),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('戻る'),
            ),
          ],
        ),
      ),
    );
  }
}