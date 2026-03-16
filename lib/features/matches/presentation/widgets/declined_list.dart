import 'package:flutter/material.dart';
import 'package:swan_match/features/matches/presentation/widgets/declined_user_tile.dart';
import 'package:swan_match/shared/models/user.dart';

class DeclinedList extends StatelessWidget {
  final List<User> users;
  final bool showAcceptAgain;

  const DeclinedList({super.key, required this.users, this.showAcceptAgain = false});

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) {
      return const Center(child: Text("No profiles found"));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: users.length,
      itemBuilder: (_, index) {
        return DeclinedUserTile(
          user: users[index],
          showAcceptAgain: showAcceptAgain,
        );
      },
    );
  }
}
