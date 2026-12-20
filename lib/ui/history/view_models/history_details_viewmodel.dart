import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';

import '../../../config/dependencies.dart';
import '../../../data/repositories/session_result/session_result_repository.dart';
import '../../../domain/models/session/session_result.dart';
import '../../../utils/date_time_utils.dart';
import '../../../utils/exceptions.dart';
import '../../../utils/result.dart';
import '../../auth/view_models/auth_viewmodel.dart';

/// 운동 기록 상세 화면의 세션 결과, 최신 기록 여부 및 저장·다운로드 상태를 보관하는 불변 상태 모델입니다.
@immutable
final class HistoryDetailsState {
  /// 화면에 표시할 완료된 운동 세션 결과.
  final SessionResult sessionResult;

  /// 사용자의 가장 최근 운동 기록인지 여부.
  final bool isLatest;

  /// 비공개 메모 저장 요청 진행 중 여부.
  final bool isSavingMemo;

  /// 완성 스케치 이미지 갤러리 저장 진행 중 여부.
  final bool isDownloadingImage;

  const HistoryDetailsState({
    required this.sessionResult,
    required this.isLatest,
    this.isSavingMemo = false,
    this.isDownloadingImage = false,
  });

  HistoryDetailsState copyWith({
    SessionResult? sessionResult,
    bool? isLatest,
    bool? isSavingMemo,
    bool? isDownloadingImage,
  }) {
    return HistoryDetailsState(
      sessionResult: sessionResult ?? this.sessionResult,
      isLatest: isLatest ?? this.isLatest,
      isSavingMemo: isSavingMemo ?? this.isSavingMemo,
      isDownloadingImage: isDownloadingImage ?? this.isDownloadingImage,
    );
  }
}

/// 특정 운동 세션([sessionId])의 상세 기록 조회, 위치 태그 보정, 비공개 메모 저장 및 이미지 다운로드를 담당하는 ViewModel입니다.
final class HistoryDetailsViewModel extends AsyncNotifier<HistoryDetailsState> {
  /// 조회 대상 운동 세션 식별자.
  final String sessionId;

  HistoryDetailsViewModel(this.sessionId);

  // 세션 결과에 유효한 행정구역 태그가 누락된 경우 역지오코딩을 수행해 태그를 보정하고 서버에 반영합니다.
  Future<SessionResult> _enrichLocationTags(
    SessionResult sessionResult,
    SessionResultRepository sessionResultRepository,
  ) async {
    if (sessionResult.locationTags.length == 3 &&
        !sessionResult.locationTags.any((tag) => tag == '알 수 없는 위치')) {
      return sessionResult;
    }

    try {
      final geocodingRepository = ref.read(geocodingRepositoryProvider);
      final tags = await geocodingRepository.resolveSessionLocationTags(
        start: sessionResult.startLocation,
        waypoint: sessionResult.waypoint,
        end: sessionResult.endLocation,
      );

      if (tags.any((tag) => tag == '알 수 없는 위치')) {
        return sessionResult;
      }

      unawaited(
        sessionResultRepository.updateLocationTags(
          sessionId: sessionId,
          locationTags: tags,
        ),
      );

      return sessionResult.copyWith(locationTags: tags);
    } catch (_) {
      return sessionResult;
    }
  }

  @override
  Future<HistoryDetailsState> build() async {
    final sessionResultRepository = ref.read(sessionResultRepositoryProvider);
    final result = await sessionResultRepository.getResultById(sessionId);

    final SessionResult sessionResult;
    switch (result) {
      case Ok(:final value):
        if (value == null) {
          throw const NotFoundException('세션 기록을 찾을 수 없습니다.');
        }
        sessionResult = value;
      case Error(:final error):
        throw error;
    }
    final enrichedResult = await _enrichLocationTags(
      sessionResult,
      sessionResultRepository,
    );

    final user = await ref.watch(authViewModelProvider.future);
    bool isLatest = false;
    if (user != null) {
      final result = await sessionResultRepository.getLatestResult(user.uid);
      switch (result) {
        case Ok(:final value):
          isLatest = value?.id == sessionId;
        case Error():
          isLatest = false;
      }
    }

    return HistoryDetailsState(
      sessionResult: enrichedResult,
      isLatest: isLatest,
    );
  }

  /// 현재 세션 결과의 비공개 메모([secretMemo])를 저장하고 상태를 갱신합니다.
  Future<Result<void>> updateSecretMemo(String secretMemo) async {
    final current = state.value;
    if (current == null) {
      return const Result.error(SessionException('세션 정보가 없습니다.'));
    }

    state = AsyncData(current.copyWith(isSavingMemo: true));

    final sessionResultRepository = ref.read(sessionResultRepositoryProvider);
    final result = await sessionResultRepository.updateSecretMemo(
      sessionId: sessionId,
      secretMemo: secretMemo,
    );
    if (!ref.mounted) {
      return result;
    }

    switch (result) {
      case Ok():
        state = AsyncData(
          current.copyWith(
            sessionResult: current.sessionResult.copyWith(
              secretMemo: () => secretMemo.trim(),
            ),
            isSavingMemo: false,
          ),
        );
      case Error():
        state = AsyncData(current.copyWith(isSavingMemo: false));
    }

    return result;
  }

  /// 원격 스토리지에서 완성 스케치 이미지를 내려받아 기기 사진 보관함에 저장합니다.
  Future<Result<void>> downloadSketchImage() async {
    final current = state.value;
    if (current == null) {
      return const Result.error(SessionException('세션 정보가 없습니다.'));
    }

    final imageUrl = current.sessionResult.resultSketchImageUrl;
    if (imageUrl == null || imageUrl.isEmpty) {
      return const Result.error(ValidationException('저장할 스케치 이미지가 없습니다.'));
    }

    state = AsyncData(current.copyWith(isDownloadingImage: true));

    final sessionResultRepository = ref.read(sessionResultRepositoryProvider);
    final downloadResult = await sessionResultRepository.downloadSketchImage(
      imageUrl,
    );
    if (!ref.mounted) {
      return downloadResult;
    }

    switch (downloadResult) {
      case Ok(:final value):
        try {
          final fileName =
              'MoveSketch_${current.sessionResult.endedAt.formattedFileTimestamp}';
          await Gal.putImageBytes(value, album: 'MoveSketch', name: fileName);
          if (!ref.mounted) {
            return const Result.ok(null);
          }
          state = AsyncData(current.copyWith(isDownloadingImage: false));
          return const Result.ok(null);
        } on GalException catch (exception) {
          if (ref.mounted) {
            state = AsyncData(current.copyWith(isDownloadingImage: false));
          }
          final message = switch (exception.type) {
            GalExceptionType.permissionDenied =>
              '사진 보관함 접근 권한이 거부되었습니다. 설정에서 권한을 허용해 주세요.',
            GalExceptionType.notEnoughSpace => '기기 저장 공간이 부족합니다.',
            _ => '스케치 이미지를 앨범에 저장하지 못했습니다.',
          };
          return Result.error(SessionException(message, cause: exception));
        } catch (exception) {
          if (ref.mounted) {
            state = AsyncData(current.copyWith(isDownloadingImage: false));
          }
          return Result.error(
            SessionException('스케치 이미지 저장 중 오류가 발생했습니다.', cause: exception),
          );
        }
      case Error(:final error):
        state = AsyncData(current.copyWith(isDownloadingImage: false));
        return Result.error(error);
    }
  }
}

/// 세션 ID([sessionId])별 [HistoryDetailsViewModel] 상태를 제공하는 자동 해제 패밀리 [AsyncNotifierProvider].
final historyDetailsViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<HistoryDetailsViewModel, HistoryDetailsState, String>(
      (sessionId) => HistoryDetailsViewModel(sessionId),
    );
