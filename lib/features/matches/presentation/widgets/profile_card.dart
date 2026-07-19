import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:swan_match/core/constants/asset_constants.dart';
import 'package:swan_match/core/router/route_names.dart';
import 'package:swan_match/core/services/subscription_manager.dart';
import 'package:swan_match/core/theme/app_colors.dart';
import 'package:swan_match/core/utils/extensions.dart';
import 'package:swan_match/features/home/cubit/home_cubit.dart';
import 'package:swan_match/features/matches/cubit/blocked_ignored_cubit.dart';
import 'package:swan_match/features/matches/cubit/matches_cubit.dart';
import 'package:swan_match/features/matches/presentation/widgets/image_section_card.dart';
import 'package:swan_match/features/subscription/presentation/widgets/show_premium_dilog.dart';
import 'package:swan_match/match_status.dart';
import 'package:swan_match/shared/models/user.dart';
import 'package:swan_match/shared/widgets/box/tag_chip.dart';
import 'package:swan_match/shared/widgets/loaders/app_loader.dart';
import 'package:swan_match/shared/widgets/my_text.dart';

class ProfileCard extends StatelessWidget {
  final User user;
  final CardType cardType;

  const ProfileCard({super.key, required this.user, required this.cardType});

  String get _photoStatus {
    final visibility = user.photoVisibility;
    if (visibility == "hidden") return "hidden";
    if (visibility == "blurred_preview") return "blurred_preview";
    if (visibility == "visible_to_matches") {
      return cardType == CardType.accepted
          ? "visible_to_matches"
          : "blurred_preview";
    }
    return "visible_to_matches";
  }

  List<String> _buildTags() {
    return [
      user.profession ?? "",
      user.educationLevel ?? "",
      user.heightCm != null ? "${user.heightCm} cm" : "",
      user.maritalStatus ?? "",
      if (user.personalityTraits.isNotEmpty) user.personalityTraits.first,
      if (user.habits.isNotEmpty) user.habits.first,
      if (user.hobbies.isNotEmpty) user.hobbies.first,
    ].where((e) => e.isNotEmpty).toList();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        return GestureDetector(
          onTap: () {
            context.push(RouteNames.matchDetails, extra: user);
          },
          child: Container(
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  blurRadius: 10,
                  color: Colors.black26,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                /// IMAGE
                ImageSectionCard(
                  imageUrl: user.profilePhotos.isNotEmpty
                      ? user.profilePhotos.first
                      : "",
                  status: _photoStatus,
                  matchStatus: user.status,
                ),

                /// CONTENT
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// NAME
                      MyText(
                        text: user.fullName ?? "",
                        fontSize: width * 0.055,
                        fontWeight: FontWeight.w600,
                      ),

                      const SizedBox(height: 4),

                      /// LOCATION
                      if (user.city != null || user.country != null)
                        MyText(
                          text: [
                            if (user.city != null && user.city!.isNotEmpty)
                              user.city,
                            if (user.country != null &&
                                user.country!.isNotEmpty)
                              user.country,
                          ].join(", "),
                        ),

                      const SizedBox(height: 10),

                      /// TAGS
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _buildTags()
                            .take(cardType == CardType.recieved ? 4 : 6)
                            .map((tag) => TagChip(tag))
                            .toList(),
                      ),

                      const SizedBox(height: 16),

                      /// BUTTONS
                      _buildCardByType(context),

                      const SizedBox(height: 12),

                      Align(
                        alignment: Alignment.center,
                        child: MyText(
                          text: context.tr.whyThisMatch,
                          textAlignment: TextAlign.center,
                          color: const Color(0xFFED7A97),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCardByType(BuildContext context) {
    switch (cardType) {
      case CardType.recommend:
        return Row(
          children: [
            Expanded(
              child: _outlineButton(
                icon: AssetConstants.closeIcon,
                text: context.tr.pass,
                onClick: () {
                  context.read<HomeCubit>().passRequest(user.matchId ?? "");
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _outlineButton(
                icon: AssetConstants.relationshipIcon,
                text: context.tr.interested,
                isDark: true,
                onClick: () async {
                  bool canSend = SubscriptionManager.I.canSendRequest();
                  if (canSend) {
                    context.read<HomeCubit>().sendRequest(
                      user.matchId ?? "",
                      user.userId ?? "",
                    );
                  } else {
                    showPremiumPaymentDialog(context);
                  }
                },
              ),
            ),
          ],
        );

      case CardType.recieved:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: _outlineButton(
                    icon: AssetConstants.closeIcon,
                    text: context.tr.decline,
                    onClick: () {
                      context.read<MatchesCubit>().rejectRequest(
                        user.matchId ?? "",
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _outlineButton(
                    icon: AssetConstants.relationshipIcon,
                    text: context.tr.accept,
                    isDark: true,
                    onClick: () {
                      context.read<MatchesCubit>().acceptRequest(
                        user.matchId ?? "",
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _outlineButton(
              icon: AssetConstants.chatIcon,
              text: context.tr.acceptAndChat,
              onClick: () async {
                bool has = SubscriptionManager.I.hasActiveSubscription();
                if (!has) {
                  showPremiumPaymentDialog(context);
                  return;
                }
                showCustomProgressDialog(context, message: "Loading chat...");

                final chat = await context.read<MatchesCubit>().acceptAndChat(
                  user.matchId ?? "",
                  user.userId ?? "",
                );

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
          ],
        );

      case CardType.accepted:
        return Row(
          children: [
            Expanded(
              child: _outlineButton(
                icon: AssetConstants.closeIcon,
                text: context.tr.remove,
                onClick: () {
                  context.read<MatchesCubit>().removeRequest(
                    user.matchId ?? "",
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _outlineButton(
                icon: AssetConstants.chatIcon,
                text: context.tr.chatNow,
                onClick: () async {
                  bool has = SubscriptionManager.I.hasActiveSubscription();
                  if (!has) {
                    showPremiumPaymentDialog(context);
                    return;
                  }
                  showCustomProgressDialog(context, message: "Loading chat...");

                  final chat = await context
                      .read<MatchesCubit>()
                      .createConversation(
                        user.matchId ?? "",
                        user.userId ?? "",
                      );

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
            ),
          ],
        );

      case CardType.sent:
        return _outlineButton(
          icon: AssetConstants.closeIcon,
          text: context.tr.revokeRequest,
          onClick: () {
            context.read<MatchesCubit>().cancelRequest(user.matchId ?? "");
          },
        );

      case CardType.blocked:
        return _outlineButton(
          icon: AssetConstants.relationshipIcon,
          text: context.tr.unblockUser,
          onClick: () {
            context.read<BlockedIgnoredCubit>().acceptRequest(
              user.matchId ?? "",
            );
          },
        );

      case CardType.passed:
        return _outlineButton(
          icon: AssetConstants.relationshipIcon,
          text: context.tr.unblockUser,
          onClick: () {
            context.read<BlockedIgnoredCubit>().sendRequest(
              user.matchId ?? "",
              user.userId ?? "",
            );
          },
        );
    }
  }

  Widget _outlineButton({
    required String text,
    required String icon,
    bool isDark = false,
    VoidCallback? onClick,
  }) {
    return OutlinedButton(
      onPressed: onClick,
      style: OutlinedButton.styleFrom(
        backgroundColor: isDark ? AppColors.primary : AppColors.cardBackground,
        side: BorderSide(
          width: 1.2,
          color: isDark ? AppColors.primary : const Color(0xFFABACAF),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            icon,
            height: 18,
            width: 18,
            color: isDark ? AppColors.textInverse : AppColors.textPrimary,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: MyText(
              text: text,
              textAlignment: TextAlign.center,
              color: isDark ? AppColors.textInverse : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
