// lib/screens/settings_page.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _formKey = GlobalKey<FormState>();
  final _webhookController = TextEditingController();
  final _senderNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _webhookController.text = prefs.getString('webhook_url') ?? '';
      _senderNameController.text = prefs.getString('sender_name') ?? '母';
    });
  }

  Future<void> _saveSettings() async {
    if (_formKey.currentState!.validate()) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('webhook_url', _webhookController.text);
      await prefs.setString('sender_name', _senderNameController.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('設定を保存しました')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('設定'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _webhookController,
                decoration: const InputDecoration(
                  labelText: 'Discord Webhook URL',
                  hintText: 'https://discord.com/api/webhooks/...',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Webhook URLを入力してください';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _senderNameController,
                decoration: const InputDecoration(
                  labelText: '送信者名',
                  hintText: '例: 母',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '送信者名を入力してください';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveSettings,
                child: const Text('保存'),
              ),
              const SizedBox(height: 20),
              const Text(
                'Discord Webhookの設定方法:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Text('1. Discordでチャンネルを右クリック\n'
                  '2. 「チャンネル設定」→「連携サービス」を選択\n'
                  '3. 「Webhookを作成」→「新しいWebhook」\n'
                  '4. 生成されたWebhook URLを上記に入力'),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _webhookController.dispose();
    _senderNameController.dispose();
    super.dispose();
  }
}