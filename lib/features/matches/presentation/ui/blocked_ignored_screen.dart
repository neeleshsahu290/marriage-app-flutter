import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swan_match/core/utils/extensions.dart';
import 'package:swan_match/features/matches/cubit/blocked_ignored_cubit.dart';
import 'package:swan_match/features/matches/cubit/blocked_ignored_state.dart';
import 'package:swan_match/features/matches/presentation/widgets/profile_card.dart';
import 'package:swan_match/match_status.dart';
import 'package:swan_match/shared/widgets/common/empty_state_widget.dart';

class BlockedIgnoredScreen extends StatelessWidget {
  const BlockedIgnoredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr.blockedIgnored)),
      body: BlocBuilder<BlockedIgnoredCubit, BlockedIgnoredState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.users.isEmpty) {
            return EmptyStateWidget(
              title: context.tr.noProfilesFoundTitle,
              subtitle: context.tr.blockedIgnoredSubtitle,
            );
          }

          return PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: state.users.length,
            itemBuilder: (_, index) {
              return ProfileCard(
                user: state.users[index],
                cardType: state.users[index].status == MatchStatus.BLOCKED.name
                    ? CardType.blocked
                    : CardType.passed,
              );
            },
          );
        },
      ),
    );
  }
}
