import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(const FamilyNotificationApp());
}

class FamilyNotificationApp extends StatelessWidget {
  const FamilyNotificationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '家族通知アプリ',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'NotoSansJP',
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _webhookUrl;
  String? _senderName;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _webhookUrl = prefs.getString('webhook_url');
      _senderName = prefs.getString('sender_name') ?? '母';
    });
  }

  Future<void> _sendDiscordMessage(String message) async {
    if (_webhookUrl == null || _webhookUrl!.isEmpty) {
      _showDialog('エラー', 'Discord Webhook URLが設定されていません。\n設定画面でWebhook URLを入力してください。');
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(_webhookUrl!),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'content': message,
          'username': _senderName,
        }),
      );

      if (response.statusCode == 204) {
        _showDialog('送信完了', 'メッセージを送信しました！');
      } else {
        _showDialog('エラー', '送信に失敗しました。\nWebhook URLを確認してください。');
      }
    } catch (e) {
      _showDialog('エラー', 'ネットワークエラーが発生しました。\nインターネット接続を確認してください。');
    }
  }

  void _showDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          content: Text(
            content,
            style: const TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'OK',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '家族通知アプリ',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, size: 28),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsPage(),
                ),
              ).then((_) => _loadSettings());
            },
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.lightBlue, Colors.white],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 設定状況の表示
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 30),
                decoration: BoxDecoration(
                  color: _webhookUrl != null && _webhookUrl!.isNotEmpty
                      ? Colors.green.shade100
                      : Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _webhookUrl != null && _webhookUrl!.isNotEmpty
                        ? Colors.green
                        : Colors.orange,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _webhookUrl != null && _webhookUrl!.isNotEmpty
                          ? Icons.check_circle
                          : Icons.warning,
                      color: _webhookUrl != null && _webhookUrl!.isNotEmpty
                          ? Colors.green
                          : Colors.orange,
                      size: 24,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _webhookUrl != null && _webhookUrl!.isNotEmpty
                            ? 'Discord設定完了'
                            : 'Discord Webhook URLを設定してください',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // おはようボタン
              Container(
                width: double.infinity,
                height: 100,
                margin: const EdgeInsets.only(bottom: 20),
                child: ElevatedButton(
                  onPressed: () => _sendDiscordMessage('おはようございます！今日も一日よろしくお願いします。'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow.shade300,
                    foregroundColor: Colors.black87,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 5,
                  ),
                  child: const Text(
                    '☀️ おはよう',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              
              // おやすみボタン
              Container(
                width: double.infinity,
                height: 100,
                margin: const EdgeInsets.only(bottom: 20),
                child: ElevatedButton(
                  onPressed: () => _sendDiscordMessage('おやすみなさい。今日もお疲れ様でした。'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo.shade300,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 5,
                  ),
                  child: const Text(
                    '🌙 おやすみ',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              
              // 緊急ボタン
              Container(
                width: double.infinity,
                height: 120,
                child: ElevatedButton(
                  onPressed: () => _sendDiscordMessage('🚨 緊急事態です！すぐに連絡してください！'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 8,
                  ),
                  child: const Text(
                    '🚨 緊急',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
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

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _webhookController = TextEditingController();
  final TextEditingController _senderNameController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  _loadSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _webhookController.text = prefs.getString('webhook_url') ?? '';
    _senderNameController.text = prefs.getString('sender_name') ?? '母';
  }

  _saveSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('webhook_url', _webhookController.text);
    await prefs.setString('sender_name', _senderNameController.text);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('設定を保存しました'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _testWebhook() async {
    if (_webhookController.text.trim().isEmpty) {
      _showDialog('エラー', 'Webhook URLを入力してください。');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse(_webhookController.text.trim()),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'content': '🧪 テスト送信：家族通知アプリの設定が完了しました！',
          'username': _senderNameController.text,
        }),
      );

      if (response.statusCode == 204) {
        _showDialog('テスト成功', 'Discordにテストメッセージを送信しました！\n設定が正しく完了しています。');
      } else {
        _showDialog('テスト失敗', 'Webhook URLが正しくありません。\nDiscordで正しいWebhook URLを確認してください。');
      }
    } catch (e) {
      _showDialog('エラー', 'ネットワークエラーが発生しました。\nインターネット接続とWebhook URLを確認してください。');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          content: Text(
            content,
            style: const TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'OK',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Discord設定',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.lightBlue, Colors.white],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '送信者名',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _senderNameController,
                style: const TextStyle(fontSize: 18),
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: '例：田中母、佐藤母',
                  hintStyle: TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                'Discord Webhook URL',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _webhookController,
                style: const TextStyle(fontSize: 18),
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'https://discord.com/api/webhooks/...',
                  hintStyle: TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saveSettings,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        '保存',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _testWebhook,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'テスト送信',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 30),
              
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '📝 Webhook URL取得方法：',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '1. Discordサーバーの設定を開く\n'
                      '2. 「連携サービス」をタップ\n'
                      '3. 「ウェブフック」→「新しいウェブフック」\n'
                      '4. 名前を設定して「ウェブフックURLをコピー」\n'
                      '5. コピーしたURLを上記に貼り付け',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}