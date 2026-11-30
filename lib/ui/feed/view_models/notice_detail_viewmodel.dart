import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/system/notice.dart';
import '../../../utils/result.dart';

/// 공지사항 ID([noticeId])에 해당하는 공지 상세 내용을 조회하는 ViewModel입니다.
final class NoticeDetailViewModel extends AsyncNotifier<Notice> {
  /// 조회 대상 공지사항 식별자.
  final String noticeId;

  NoticeDetailViewModel(this.noticeId);

  @override
  Future<Notice> build() async {
    final noticeRepository = ref.watch(noticeRepositoryProvider);
    final result = await noticeRepository.getNoticeById(noticeId);

    return switch (result) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };
  }
}

/// 공지사항 ID([noticeId])별 [NoticeDetailViewModel] 상태를 제공하는 자동 해제 패밀리 [AsyncNotifierProvider].
final noticeDetailViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<NoticeDetailViewModel, Notice, String>(
      (noticeId) => NoticeDetailViewModel(noticeId),
    );
