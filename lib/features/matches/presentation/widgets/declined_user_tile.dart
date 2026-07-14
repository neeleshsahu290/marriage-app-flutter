import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swan_match/features/matches/cubit/declined_requests_cubit.dart';
import 'package:swan_match/shared/models/user.dart';
import 'package:swan_match/shared/widgets/my_text.dart';

class DeclinedUserTile extends StatelessWidget {
  final User user;
  final bool showAcceptAgain;

  const DeclinedUserTile({
    super.key,
    required this.user,
    this.showAcceptAgain = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: CachedNetworkImageProvider(
            user.profilePhotos.isNotEmpty ? user.profilePhotos.first : "",
          ),
        ),
        title: Text(user.fullName ?? ""),
        subtitle: Text(user.city ?? ""),
        trailing: showAcceptAgain
            ? ElevatedButton(
                onPressed: () {
                  context.read<DeclinedRequestsCubit>().acceptAgain(user);
                },
                child: MyText(text: "Accept Again"),
              )
            : null,
      ),
    );
  }
}
