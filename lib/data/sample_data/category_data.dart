import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/category_model.dart';

const sampleCategories = <CategoryModel>[
  CategoryModel(
    name: 'Somali',
    icon: Icons.rice_bowl_rounded,
    color: AppColors.paleOrange,
  ),
  CategoryModel(
    name: 'Italian',
    icon: Icons.local_pizza_rounded,
    color: Color(0xFFE7F0E3),
  ),
  CategoryModel(
    name: 'Asian',
    icon: Icons.ramen_dining_rounded,
    color: Color(0xFFFFE9E4),
  ),
  CategoryModel(
    name: 'Middle Eastern',
    icon: Icons.kebab_dining_rounded,
    color: Color(0xFFF3E9D8),
  ),
  CategoryModel(
    name: 'American',
    icon: Icons.lunch_dining_rounded,
    color: Color(0xFFE4ECF6),
  ),
  CategoryModel(
    name: 'Indian',
    icon: Icons.whatshot_rounded,
    color: Color(0xFFF8E9CC),
  ),
  CategoryModel(
    name: 'Healthy meals',
    icon: Icons.eco_rounded,
    color: Color(0xFFE7F0E3),
  ),
  CategoryModel(
    name: 'Desserts',
    icon: Icons.cake_rounded,
    color: Color(0xFFF5E4ED),
  ),
  CategoryModel(
    name: 'Breakfast',
    icon: Icons.egg_alt_rounded,
    color: Color(0xFFFFE9D7),
  ),
];
