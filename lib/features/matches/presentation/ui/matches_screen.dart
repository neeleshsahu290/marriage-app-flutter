import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swan_match/core/router/route_names.dart';
import 'package:swan_match/core/theme/app_colors.dart';
import 'package:swan_match/core/utils/extensions.dart';
import 'package:swan_match/features/matches/cubit/matches_cubit.dart';
import 'package:swan_match/features/matches/cubit/matches_state.dart';
import 'package:swan_match/features/matches/presentation/widgets/action_section_card.dart';
import 'package:swan_match/features/matches/presentation/widgets/match_card_small.dart';
import 'package:swan_match/match_status.dart';
import 'package:swan_match/shared/models/user.dart';
import 'package:swan_match/shared/widgets/common/empty_state_widget.dart';
import 'package:swan_match/shared/widgets/my_text.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  int selectedTab = 0;

  @override
  void initState() {
    super.initState();
    context.read<MatchesCubit>().loadAll();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            const SizedBox(height: 12),

            /// TABS
            _buildTabs(),

            const SizedBox(height: 6),

            /// MATCH LIST
            Expanded(
              child: BlocBuilder<MatchesCubit, MatchesState>(
                builder: (context, state) {
                  return IndexedStack(
                    index: selectedTab,
                    children: [
                      _buildMatchList(
                        state.received,
                        CardType.recieved,
                        state.receivedStatus,
                      ),
                      _buildMatchList(
                        state.accepted,
                        CardType.accepted,
                        state.acceptedStatus,
                      ),
                      _buildMatchList(
                        state.sent,
                        CardType.sent,
                        state.sentStatus,
                      ),
                    ],
                  );
                },
              ),
            ),

            /// PINNED ACTION CARDS
            _buildBottomActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(
          top: BorderSide(color: AppColors.textSecondary.withOpacity(.1)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ActionSectionCard(
            title: context.tr.declinedRequests,
            icon: Icons.block_flipped,
            route: RouteNames.declinedRequests,
          ),

          ActionSectionCard(
            title: context.tr.blockedIgnored,
            icon: Icons.person_off,
            route: RouteNames.blockedIgnored,
          ),
        ],
      ),
    );
  }

  /// ---------------- TABS ----------------

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: BlocBuilder<MatchesCubit, MatchesState>(
        builder: (context, state) {
          return Row(
            children: [
              _tabButton(
                label: context.tr.matchesReceived,
                isSelected: selectedTab == 0,
                count: state.received.length,
                onTap: () => setState(() => selectedTab = 0),
              ),
              _tabButton(
                label: context.tr.matchesAccepted,
                isSelected: selectedTab == 1,
                count: state.accepted.length,
                onTap: () => setState(() => selectedTab = 1),
              ),
              _tabButton(
                label: context.tr.matchesSent,
                isSelected: selectedTab == 2,
                count: state.sent.length,
                onTap: () => setState(() => selectedTab = 2),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _tabButton({
    required String label,
    required bool isSelected,
    required int count,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary.withOpacity(.1)
                  : AppColors.cardBackground,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.textSecondary.withOpacity(.3),
              ),
            ),
            child: Center(
              child: MyText(
                text: "$label ($count)",
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// ---------------- MATCH LIST ----------------

  Widget _buildMatchList(
    List<User> users,
    CardType type,
    MatchesLoadStatus status,
  ) {
    if (status == MatchesLoadStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (status == MatchesLoadStatus.empty) {
      return _emptyByType(type);
    }

    if (status == MatchesLoadStatus.error) {
      return Center(
        child: MyText(text: context.tr.genericError, color: Colors.red),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: users.length,
      itemBuilder: (context, index) {
        return MatchCardSmall(user: users[index], type: type);
      },
    );
  }

  /// ---------------- EMPTY STATES ----------------

  Widget _emptyByType(CardType type) {
    switch (type) {
      case CardType.recieved:
        return EmptyStateWidget(
          title: context.tr.emptyReceivedTitle,
          subtitle: context.tr.emptyReceivedSubtitle,
        );

      case CardType.accepted:
        return EmptyStateWidget(
          title: context.tr.emptyAcceptedTitle,
          subtitle: context.tr.emptyAcceptedSubtitle,
        );

      case CardType.sent:
        return EmptyStateWidget(
          title: context.tr.emptySentTitle,
          subtitle: context.tr.emptySentSubtitle,
        );

      case CardType.recommend:
        return EmptyStateWidget(
          title: context.tr.noProfilesFoundTitle,
          subtitle: context.tr.findingBetterMatches,
        );

      case CardType.blocked:
        return EmptyStateWidget(
          title: context.tr.noBlockedProfiles,
          subtitle: context.tr.blockedProfilesAppearHere,
        );

      case CardType.passed:
        return EmptyStateWidget(
          title: context.tr.noIgnoredProfiles,
          subtitle: context.tr.ignoredProfilesAppearHere,
        );
    }
  }
}
