import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkMode = true;
  bool _trueBlack = false;
  bool _verticalReader = true;
  bool _dataSaver = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            value: _darkMode,
            onChanged: (value) => setState(() => _darkMode = value),
          ),
          SwitchListTile(
            title: const Text('True-black AMOLED'),
            value: _trueBlack,
            onChanged: (value) => setState(() => _trueBlack = value),
          ),
          SwitchListTile(
            title: const Text('Vertical reader'),
            value: _verticalReader,
            onChanged: (value) => setState(() => _verticalReader = value),
          ),
          SwitchListTile(
            title: const Text('Data saver'),
            subtitle: const Text('Limit decoded image cache size'),
            value: _dataSaver,
            onChanged: (value) => setState(() => _dataSaver = value),
          ),
        ],
      ),
    );
  }
}
