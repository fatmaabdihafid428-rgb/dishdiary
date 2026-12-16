import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/recipe_model.dart';
import '../../models/user_model.dart';
import '../../shared/widgets/recipe_widgets.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({
    super.key,
    required this.recipeCount,
    required this.pendingCount,
    required this.onManage,
    required this.onApprovals,
    required this.onUsers,
  });

  final int recipeCount;
  final int pendingCount;
  final VoidCallback onManage;
  final VoidCallback onApprovals;
  final VoidCallback onUsers;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.brown,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.admin_panel_settings_rounded,
                  color: AppColors.orange,
                  size: 28,
                ),
                SizedBox(height: 12),
                Text(
                  'Kitchen control',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Review recipes and keep the community table welcoming.',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  label: 'Published recipes',
                  value: '$recipeCount',
                  icon: Icons.menu_book_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricCard(
                  label: 'Needs review',
                  value: '$pendingCount',
                  icon: Icons.pending_actions_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          _AdminAction(
            icon: Icons.restaurant_menu_rounded,
            title: 'Manage recipes',
            subtitle: 'Edit or remove recipes',
            onTap: onManage,
          ),
          const SizedBox(height: 9),
          _AdminAction(
            icon: Icons.fact_check_rounded,
            title: 'Recipe approvals',
            subtitle: '$pendingCount submissions waiting for review',
            onTap: onApprovals,
          ),
          const SizedBox(height: 9),
          _AdminAction(
            icon: Icons.people_alt_rounded,
            title: 'View users',
            subtitle: 'Community account overview',
            onTap: onUsers,
          ),
          const SizedBox(height: 17),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0E8),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Admin writes require a trusted Firebase admin custom claim. Ordinary users cannot grant themselves administrator access.',
              style: TextStyle(
                color: AppColors.brown,
                fontSize: 11,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.orange),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.brown,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _AdminAction extends StatelessWidget {
  const _AdminAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.paleOrange,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: AppColors.orange),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
        ),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.muted,
        ),
        onTap: onTap,
      ),
    );
  }
}

class ManageRecipesScreen extends StatelessWidget {
  const ManageRecipesScreen({
    super.key,
    required this.recipes,
    required this.onEdit,
    required this.onDelete,
  });

  final List<RecipeModel> recipes;
  final ValueChanged<RecipeModel> onEdit;
  final ValueChanged<RecipeModel> onDelete;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage recipes')),
      body: recipes.isEmpty
          ? const EmptyState(
              icon: Icons.menu_book_rounded,
              title: 'No recipes to manage',
              subtitle: 'Recipes will show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: recipes.length,
              separatorBuilder: (context, index) => const SizedBox(height: 9),
              itemBuilder: (context, index) {
                final recipe = recipes[index];
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: SizedBox(
                        width: 54,
                        height: 54,
                        child: FoodImage(url: recipe.imageUrl),
                      ),
                    ),
                    title: Text(
                      recipe.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    subtitle: Text(
                      '${recipe.cuisine} · ${recipe.isApproved ? 'Published' : 'Pending'}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (action) =>
                          action == 'edit' ? onEdit(recipe) : onDelete(recipe),
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text('Edit recipe'),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete recipe'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class RecipeApprovalScreen extends StatelessWidget {
  const RecipeApprovalScreen({
    super.key,
    required this.recipes,
    required this.onApprove,
    required this.onReject,
    required this.onEdit,
  });

  final List<RecipeModel> recipes;
  final ValueChanged<RecipeModel> onApprove;
  final ValueChanged<RecipeModel> onReject;
  final ValueChanged<RecipeModel> onEdit;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recipe approvals')),
      body: recipes.isEmpty
          ? const EmptyState(
              icon: Icons.task_alt_rounded,
              title: 'All caught up!',
              subtitle: 'There are no recipes waiting for review.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: recipes.length,
              separatorBuilder: (context, index) => const SizedBox(height: 13),
              itemBuilder: (context, index) {
                final recipe = recipes[index];
                return Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(19),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 155,
                        width: double.infinity,
                        child: FoodImage(url: recipe.imageUrl),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              recipe.name,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${recipe.cuisine} · submitted by ${recipe.author}',
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              recipe.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, height: 1.4),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => onReject(recipe),
                                    child: const Text('Reject'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => onEdit(recipe),
                                    child: const Text('Edit'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => onApprove(recipe),
                                    child: const Text('Approve'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({
    super.key,
    required this.users,
    required this.verifiedAdminUid,
  });

  final List<UserModel> users;
  final String verifiedAdminUid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Community users')),
      body: users.isEmpty
          ? const EmptyState(
              icon: Icons.people_outline_rounded,
              title: 'No user profiles yet',
              subtitle: 'Registered DishDiary accounts will appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: users.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final user = users[index];
                return ListTile(
                  tileColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.paleOrange,
                    foregroundColor: AppColors.orange,
                    child: Text(user.name.isEmpty ? 'D' : user.name[0]),
                  ),
                  title: Text(
                    user.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: Text(
                    user.email,
                    style: const TextStyle(fontSize: 11),
                  ),
                  trailing: Text(
                    user.uid == verifiedAdminUid
                        ? 'Admin (verified)'
                        : 'Unverified',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 10,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
