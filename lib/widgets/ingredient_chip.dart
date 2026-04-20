import 'package:flutter/material.dart';
import '../models/ingredient.dart';
import '../theme/app_theme.dart';

class IngredientChip extends StatelessWidget {
  final Ingredient ingredient;
  final VoidCallback? onDelete;
  final bool selected;

  const IngredientChip({
    super.key,
    required this.ingredient,
    this.onDelete,
    this.selected = true,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: Chip(
        avatar: Text(ingredient.emoji, style: const TextStyle(fontSize: 16)),
        label: Text(
          ingredient.name,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: selected ? AppTheme.primaryDark : AppTheme.textSecondary,
          ),
        ),
        backgroundColor: selected
            ? AppTheme.primary.withOpacity(0.12)
            : Colors.grey.withOpacity(0.1),
        side: BorderSide(
          color: selected ? AppTheme.primary.withOpacity(0.4) : Colors.transparent,
        ),
        deleteIcon: onDelete != null
            ? Icon(Icons.close_rounded, size: 16,
                color: selected ? AppTheme.primaryDark : AppTheme.textSecondary)
            : null,
        onDeleted: onDelete,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}
