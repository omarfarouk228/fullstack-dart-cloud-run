import 'package:flutter/material.dart';
import 'package:shared_models/shared_models.dart';

class CategoryStyle {
  const CategoryStyle({required this.label, required this.icon, required this.color});

  final String label;
  final IconData icon;
  final Color color;
}

const Map<FeedbackCategory, CategoryStyle> categoryStyles = {
  FeedbackCategory.uiUx: CategoryStyle(
    label: 'UI/UX',
    icon: Icons.palette_outlined,
    color: Color(0xFF8B5CF6),
  ),
  FeedbackCategory.performance: CategoryStyle(
    label: 'Performance',
    icon: Icons.speed_outlined,
    color: Color(0xFF0EA5E9),
  ),
  FeedbackCategory.featureRequest: CategoryStyle(
    label: 'Feature request',
    icon: Icons.lightbulb_outline,
    color: Color(0xFFF59E0B),
  ),
  FeedbackCategory.bug: CategoryStyle(
    label: 'Bug',
    icon: Icons.bug_report_outlined,
    color: Color(0xFFEF4444),
  ),
  FeedbackCategory.other: CategoryStyle(
    label: 'Other',
    icon: Icons.more_horiz,
    color: Color(0xFF64748B),
  ),
};

CategoryStyle styleFor(FeedbackCategory category) => categoryStyles[category]!;
