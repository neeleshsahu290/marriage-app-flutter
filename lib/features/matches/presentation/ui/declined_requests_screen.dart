import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swan_match/features/matches/cubit/declined_requests_state.dart';
import 'package:swan_match/features/matches/presentation/widgets/declined_list.dart';
import '../../cubit/declined_requests_cubit.dart';

class DeclinedRequestsScreen extends StatelessWidget {
  const DeclinedRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _DeclinedRequestsView();
  }
}

class _DeclinedRequestsView extends StatelessWidget {
  const _DeclinedRequestsView();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Declined Requests"),
          bottom: const TabBar(
            tabs: [
              Tab(text: "They Declined"),
              Tab(text: "I Declined"),
            ],
          ),
        ),
        body: BlocBuilder<DeclinedRequestsCubit, DeclinedRequestsState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return TabBarView(
              children: [
                DeclinedList(users: state.theyDeclined),
                DeclinedList(users: state.iDeclined, showAcceptAgain: true),
              ],
            );
          },
        ),
      ),
    );
  }
}
