import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:swan_match/core/theme/app_colors.dart';
import 'package:swan_match/features/matches/cubit/matches_cubit.dart';
import 'package:swan_match/shared/widgets/my_text.dart';

class ActionSectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final String route;

  const ActionSectionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.route,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: width * 0.04, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () async {
            await context.push(route);
            if (context.mounted) {
              context.read<MatchesCubit>().loadAll();
            }
          },
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.textSecondary.withOpacity(.15),
              ),
            ),
            child: Row(
              children: [
                /// SMALL ICON
                Container(
                  height: 32,
                  width: 32,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 16, color: AppColors.primary),
                ),

                const SizedBox(width: 10),

                /// TITLE
                Expanded(
                  child: MyText(
                    text: title,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                /// ARROW
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: AppColors.textSecondary.withOpacity(.7),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
