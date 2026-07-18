import 'package:flutter/material.dart';
import 'package:swan_match/core/theme/app_colors.dart';
import 'package:swan_match/core/utils/extensions.dart';

class PlanCard extends StatelessWidget {
  final String title;
  final String price;
  final String duration;
  final bool best;
  final bool selected;
  final VoidCallback onTap;
  final String? badgeText;
  final Color? badgeColor;
  final bool isActive;

  const PlanCard({
    super.key,
    required this.title,
    required this.price,
    required this.duration,
    required this.best,
    required this.selected,
    required this.onTap,
    this.badgeText,
    this.badgeColor,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),

          decoration: BoxDecoration(
            color: isActive
                ? Colors.amber.shade50.withOpacity(0.5)
                : (selected
                    ? AppColors.secondary.withOpacity(.35)
                    : AppColors.surface),

            borderRadius: BorderRadius.circular(14),

            border: Border.all(
              color: isActive
                  ? Colors.amber.shade700
                  : (selected ? AppColors.primary : AppColors.border),
              width: isActive ? 3 : (selected ? 2 : 1),
            ),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.amber.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// TOP ROW
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),

                        if (badgeText != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor ?? AppColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              badgeText!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ] else if (best) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              context.tr.bestLabel,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  /// PRICE RIGHT
                  Text(
                    price,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),

                  if (selected)
                    const Padding(
                      padding: EdgeInsets.only(left: 6),
                      child: Icon(Icons.check_circle, color: AppColors.primary),
                    ),
                ],
              ),

              const SizedBox(height: 4),

              /// DURATION
              Text(
                duration,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 8),

              /// FEATURES GRID
              Row(
                children: [
                  Expanded(child: _feature(context.tr.unlimitedChat)),

                  Expanded(child: _feature(context.tr.seeLikes)),
                ],
              ),

              const SizedBox(height: 4),

              Row(
                children: [
                  Expanded(child: _feature(context.tr.priorityProfile)),

                  Expanded(child: _feature(context.tr.moreMatches)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _feature(String text) {
    return Row(
      children: [
        const Icon(Icons.check_circle, size: 14, color: AppColors.primary),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
