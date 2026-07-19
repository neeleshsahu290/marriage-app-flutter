import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:swan_match/core/router/route_names.dart';
import 'package:swan_match/core/services/subscription_manager.dart';
import 'package:swan_match/core/theme/app_colors.dart';
import 'package:swan_match/core/utils/extensions.dart';
import 'package:swan_match/features/matches/cubit/blocked_ignored_cubit.dart';
import 'package:swan_match/features/matches/cubit/matches_cubit.dart';
import 'package:swan_match/features/subscription/presentation/widgets/show_premium_dilog.dart';
import 'package:swan_match/match_status.dart';
import 'package:swan_match/shared/models/user.dart';
import 'package:swan_match/shared/widgets/loaders/app_loader.dart';
import 'package:swan_match/shared/widgets/my_text.dart';

class MatchCardSmall extends StatelessWidget {
  final User user;
  final CardType type;

  const MatchCardSmall({super.key, required this.user, required this.type});

  bool get _shouldBlur {
    final visibility = user.photoVisibility;
    if (visibility == "hidden" || visibility == "blurred_preview") return true;
    if (visibility == "visible_to_matches") {
      return type != CardType.accepted;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(blurRadius: 8, color: Colors.black12, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          /// PROFILE IMAGE
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 70,
              height: 70,
              child: user.photoVisibility == "hidden"
                  ? Container(
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.person, size: 40, color: Colors.grey),
                    )
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: user.profilePhotos.isNotEmpty ? user.profilePhotos.first : "",
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(color: Colors.grey.shade200),
                          errorWidget: (_, __, ___) => const Icon(Icons.person, size: 40),
                        ),
                        if (_shouldBlur)
                          ClipRect(
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                              child: Container(
                                color: Colors.black.withOpacity(0.2),
                                child: const Center(
                                  child: Icon(
                                    Icons.lock,
                                    color: Colors.white70,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ),

          const SizedBox(width: 12),

          /// DETAILS
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MyText(
                  text: user.fullName ?? "",
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),

                const SizedBox(height: 4),

                if (user.city != null)
                  MyText(
                    text: user.city!,
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),

                const SizedBox(height: 6),

                Wrap(
                  spacing: 6,
                  children: [
                    if (user.profession != null) _tag(user.profession!),

                    if (user.educationLevel != null) _tag(user.educationLevel!),
                  ],
                ),

                const SizedBox(height: 8),

                _buildActions(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ---------------- ACTION BUTTONS ----------------

  Widget _buildActions(BuildContext context) {
    switch (type) {
      /// ---------------- RECEIVED ----------------
      case CardType.recieved:
        return Row(
          children: [
            _actionBtn(
              text: context.tr.decline,
              color: AppColors.textSecondary,
              onTap: () {
                context.read<MatchesCubit>().rejectRequest(user.matchId ?? "");
              },
            ),
            const SizedBox(width: 8),
            _actionBtn(
              text: context.tr.accept,
              color: AppColors.primary,
              onTap: () {
                context.read<MatchesCubit>().acceptRequest(user.matchId ?? "");
              },
            ),
          ],
        );

      /// ---------------- ACCEPTED ----------------
      case CardType.accepted:
        return Row(
          children: [
            _actionBtn(
              text: context.tr.chatNow,
              color: AppColors.primary,
              onTap: () async {
                bool has = SubscriptionManager.I.hasActiveSubscription();
                if (!has) {
                  showPremiumPaymentDialog(context);
                  return;
                }
                showCustomProgressDialog(context, message: "Loading chat...");

                final chat = await context
                    .read<MatchesCubit>()
                    .createConversation(user.matchId ?? "", user.userId ?? "");

                if (context.mounted) {
                  dismissCustomProgressDialog(context);
                }

                if (chat == null) return;

                context.push(
                  RouteNames.chatItem,
                  extra: {
                    "conversationId": chat.conversationId,
                    "userId": chat.userId,
                    "matchId": chat.matchId,
                  },
                );
              },
            ),
            const SizedBox(width: 8),
            _actionBtn(
              text: context.tr.remove,
              color: AppColors.textSecondary,
              onTap: () {
                context.read<MatchesCubit>().removeRequest(user.matchId ?? "");
              },
            ),
          ],
        );

      /// ---------------- SENT ----------------
      case CardType.sent:
        return _actionBtn(
          text: context.tr.revokeRequest,
          color: AppColors.textSecondary,
          onTap: () {
            context.read<MatchesCubit>().cancelRequest(user.matchId ?? "");
          },
        );

      /// ---------------- BLOCKED ----------------
      // case CardType.blocked:
      //   return _actionBtn(
      //     text: context.tr.unblockUser,
      //     color: AppColors.primary,
      //     onTap: () {
      //       context
      //           .read<BlockedIgnoredCubit>()
      //           .acceptRequest(user.matchId ?? "");
      //     },
      //   );

      // /// ---------------- PASSED ----------------
      // case CardType.passed:
      //   return _actionBtn(
      //     text: context.tr.sendRequest,
      //     color: AppColors.primary,
      //     onTap: () {
      //       context.read<BlockedIgnoredCubit>().sendRequest(
      //             user.matchId ?? "",
      //             user.userId ?? "",
      //           );
      //     },
      //   );

      default:
        return const SizedBox();
    }
  }

  /// ---------------- TAG ----------------

  Widget _tag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.secondary.withOpacity(.8),
        borderRadius: BorderRadius.circular(6),
      ),
      child: MyText(text: text, fontSize: 11),
    );
  }

  /// ---------------- ACTION BUTTON ----------------

  Widget _actionBtn({
    required String text,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(.25)),
          ),
          child: MyText(
            text: text,
            fontSize: 13,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
