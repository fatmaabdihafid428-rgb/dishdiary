import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/form_validators.dart';
import '../../models/user_model.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.user,
    required this.onEdit,
    required this.onSettings,
    required this.onAbout,
    required this.onAdmin,
    required this.onLogin,
    required this.onMyRecipes,
    required this.isAuthenticated,
    required this.canManageRecipes,
  });

  final UserModel user;
  final VoidCallback onEdit;
  final VoidCallback onSettings;
  final VoidCallback onAbout;
  final VoidCallback onAdmin;
  final VoidCallback onLogin;
  final VoidCallback onMyRecipes;
  final bool isAuthenticated;
  final bool canManageRecipes;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
      children: [
        Text('My profile', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            children: [
              Container(
                width: 76,
                height: 76,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.paleOrange,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Text(
                  user.name.isEmpty ? 'D' : user.name.trim()[0].toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.orange,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(user.name, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                user.email,
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
              const SizedBox(height: 9),
              Text(
                user.bio,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 17),
                label: const Text('Edit profile'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.brown,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _ProfileStat(value: '${user.recipeCount}', label: 'Recipes'),
                  _ProfileStat(
                    value: '${user.favoriteCount}',
                    label: 'Favorites',
                  ),
                  _ProfileStat(value: '12', label: 'Following'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _ProfileMenu(
          icon: Icons.menu_book_outlined,
          label: 'My cookbook',
          onTap: onMyRecipes,
        ),
        _ProfileMenu(
          icon: Icons.tune_rounded,
          label: 'Settings',
          onTap: onSettings,
        ),
        _ProfileMenu(
          icon: Icons.info_outline_rounded,
          label: 'About DishDiary',
          onTap: onAbout,
        ),
        if (canManageRecipes) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.paleOrange.withValues(alpha: .75),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.admin_panel_settings_outlined,
                      color: AppColors.orange,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Course demo tools',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.brown,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                const Text(
                  'Administrator access is verified by Firebase custom claims and enforced by Firestore security rules.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 7),
                TextButton(
                  onPressed: onAdmin,
                  child: const Text('Open admin dashboard'),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: onLogin,
          icon: const Icon(Icons.logout_rounded, size: 18),
          label: Text(
            isAuthenticated ? 'Sign out' : 'Sign in / switch account',
          ),
          style: TextButton.styleFrom(foregroundColor: AppColors.muted),
        ),
      ],
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: AppColors.brown,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenu extends StatelessWidget {
  const _ProfileMenu({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          leading: Icon(icon, color: AppColors.orange),
          title: Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.muted,
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    required this.user,
    required this.onSave,
  });

  final UserModel user;
  final ValueChanged<UserModel> onSave;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _bio;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.user.name);
    _email = TextEditingController(text: widget.user.email);
    _bio = TextEditingController(text: widget.user.bio);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _bio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: Form(
        key: _key,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Name',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
            const SizedBox(height: 7),
            TextFormField(
              controller: _name,
              validator: (value) =>
                  FormValidators.requiredText(value, field: 'Name'),
            ),
            const SizedBox(height: 16),
            const Text(
              'Email',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
            const SizedBox(height: 7),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: FormValidators.email,
            ),
            const SizedBox(height: 16),
            const Text(
              'A little about you',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
            const SizedBox(height: 7),
            TextFormField(controller: _bio, maxLines: 3),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                if (!_key.currentState!.validate()) return;
                widget.onSave(
                  widget.user.copyWith(
                    name: _name.text.trim(),
                    email: _email.text.trim(),
                    bio: _bio.text.trim(),
                  ),
                );
              },
              child: const Text('Save profile'),
            ),
          ],
        ),
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About DishDiary')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            width: 76,
            height: 76,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.orange,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.restaurant_menu_rounded,
              color: Colors.white,
              size: 39,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Discover. Cook. Enjoy.',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 10),
          const Text(
            'DishDiary is a recipe discovery and cooking companion celebrating traditional Somali cuisine alongside the flavors of the world. Collect recipes, learn a new dish, and share the food that brings people together.',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 14,
              height: 1.65,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Built for a Flutter course final assignment. Recipe descriptions and ingredient lists are sample demonstration content. Food photography is loaded from Unsplash.',
            style: TextStyle(color: AppColors.brown, fontSize: 13, height: 1.6),
          ),
          const SizedBox(height: 16),
          const Text(
            'DishDiary uses Firebase Authentication and Cloud Firestore for accounts, recipes, and favorites. Published discovery recipes are loaded from your Firebase project.',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 12,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
