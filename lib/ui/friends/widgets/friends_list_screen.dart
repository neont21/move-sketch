import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../routing/routes.dart';
import '../../core/widgets/error_retry_view.dart';
import '../view_models/friends_viewmodel.dart';
import 'my_friend_list_view.dart';
import 'requested_friend_list_view.dart';

class FriendsListScreen extends ConsumerWidget {
  const FriendsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final friendsState = ref.watch(friendsViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('친구'),
        actions: [
          IconButton(
            onPressed: () {
              context.go(Routes.meFriendsSearch);
            },
            icon: Icon(Icons.search),
          ),
        ],
      ),
      body: friendsState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorRetryView.fromError(
          error: error,
          defaultMessage: '친구 목록을 불러오지 못했습니다.',
          onRetry: () => ref.invalidate(friendsViewModelProvider),
        ),
        data: (state) {
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(friendsViewModelProvider);
              await ref.read(friendsViewModelProvider.future);
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RequestedFriendListView(requests: state.receivedRequests),
                  MyFriendListView(friends: state.friends),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
