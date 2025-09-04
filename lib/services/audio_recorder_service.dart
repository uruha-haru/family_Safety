import 'dart:async';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class AudioRecorderService {
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  String? _currentRecordingPath;

  bool get isRecording => _isRecording;
  String? get currentRecordingPath => _currentRecordingPath;

  // 録音を開始
  Future<void> startRecording() async {
  try {
    if (await _audioRecorder.hasPermission()) {
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final path = '${directory.path}/recording_$timestamp.m4a';
      _currentRecordingPath = path;  // パスを先に設定
      
      await _audioRecorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: path,  // ここで直接pathを使用
      );
      _isRecording = true;
    }
  } catch (e) {
    _isRecording = false;
    _currentRecordingPath = null;
    rethrow;
  }
}

  // 録音を停止
  Future<String?> stopRecording() async {
    if (!_isRecording) return null;
    
    final path = _currentRecordingPath;
    await _audioRecorder.stop();
    _isRecording = false;
    
    return path;
  }

  // 録音をキャンセル
  Future<void> cancelRecording() async {
    if (!_isRecording) return;
    
    await _audioRecorder.stop();
    _isRecording = false;
    if (_currentRecordingPath != null) {
      final file = File(_currentRecordingPath!);
      if (await file.exists()) {
        await file.delete();
      }
      _currentRecordingPath = null;
    }
  }

  // リソースの解放
  Future<void> dispose() async {
    if (_isRecording) {
      await _audioRecorder.stop();
    }
    await _audioRecorder.dispose();
    _isRecording = false;
    _currentRecordingPath = null;
  }
}