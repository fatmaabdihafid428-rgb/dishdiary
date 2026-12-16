import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.onAbout});

  final VoidCallback onAbout;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _tips = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'PREFERENCES',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14),
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text(
              'Recipe notifications',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            subtitle: const Text(
              'New recipes and community highlights',
              style: TextStyle(fontSize: 11),
            ),
            value: _notifications,
            activeTrackColor: AppColors.sage,
            onChanged: (value) => setState(() => _notifications = value),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14),
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text(
              'Cooking inspiration',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            subtitle: const Text(
              'A little fresh inspiration each week',
              style: TextStyle(fontSize: 11),
            ),
            value: _tips,
            activeTrackColor: AppColors.sage,
            onChanged: (value) => setState(() => _tips = value),
          ),
          const SizedBox(height: 22),
          const Text(
            'ABOUT',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          ListTile(
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            leading: const Icon(
              Icons.info_outline_rounded,
              color: AppColors.orange,
            ),
            title: const Text(
              'About DishDiary',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: widget.onAbout,
          ),
          const SizedBox(height: 22),
          const Text(
            'DishDiary · Demo build 1.0.0',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
