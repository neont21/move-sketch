import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/enums/character_type.dart';
import '../../../domain/models/enums/session_status.dart';
import '../../../domain/models/enums/sync_status.dart';
import '../../../domain/models/fixed/sketch_composition.dart';
import '../../../domain/models/session/session_result.dart';
import '../../../domain/models/session/tracking_session.dart';
import '../../../utils/date_time_utils.dart';
import '../../../utils/exceptions.dart';
import '../../../utils/polyline_utils.dart';
import '../../../utils/result.dart';
import '../../auth/view_models/auth_viewmodel.dart';

/// 세션 완료 결과 화면의 세션 정보, 조합된 스케치 파츠, 렌더링 이미지 및 동기화 상태를 보관하는 불변 상태 모델입니다.
@immutable
final class SessionResultState {
  /// 완료 처리된 운동 세션 데이터.
  final TrackingSession session;

  /// 원격 동기화까지 완료되었거나 오프라인 큐에 적재된 최종 세션 결과.
  final SessionResult? sessionResult;

  /// 미션 달성 티어에 따라 조합된 스케치 파츠 구성 정보.
  final SketchComposition sketchComposition;

  /// 결과 화면에 표시할 사용자 대표 캐릭터 유형.
  final CharacterType character;

  /// 오프스크린 캔버스로 렌더링된 스케치 이미지 PNG 바이트.
  final Uint8List? sketchBytes;

  /// 원격 스토리지에 업로드된 스케치 이미지 URL.
  final String? sketchImageUrl;

  /// 저장 또는 재동기화 요청 진행 중 여부.
  final bool isSubmitting;

  const SessionResultState({
    required this.session,
    this.sessionResult,
    required this.sketchComposition,
    required this.character,
    this.sketchBytes,
    this.sketchImageUrl,
    this.isSubmitting = false,
  });

  SessionResultState copyWith({
    TrackingSession? session,
    SessionResult? sessionResult,
    SketchComposition? sketchComposition,
    CharacterType? character,
    Uint8List? sketchBytes,
    String? sketchImageUrl,
    bool? isSubmitting,
  }) {
    return SessionResultState(
      session: session ?? this.session,
      sessionResult: sessionResult ?? this.sessionResult,
      sketchComposition: sketchComposition ?? this.sketchComposition,
      character: character ?? this.character,
      sketchBytes: sketchBytes ?? this.sketchBytes,
      sketchImageUrl: sketchImageUrl ?? this.sketchImageUrl,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

/// 세션 완료 시 스케치 파츠 조합·렌더링·원격 저장 및 갤러리 다운로드·동기화 재시도를 담당하는 ViewModel입니다.
final class SessionResultViewModel extends AsyncNotifier<SessionResultState> {
  /// 완료 처리 대상 운동 세션 식별자.
  final String sessionId;

  SessionResultViewModel(this.sessionId);

  @override
  Future<SessionResultState> build() async {
    final sessionRepository = ref.read(sessionRepositoryProvider);

    final result = await sessionRepository.getSession(sessionId);
    TrackingSession? session;
    switch (result) {
      case Ok(:final value):
        session = value;
      case Error(:final error):
        throw error;
    }

    if (session == null) {
      final result = await sessionRepository.getActiveSession();
      switch (result) {
        case Ok(:final value):
          if (value != null && value.id == sessionId) {
            session = value;
          }
        case Error(:final error):
          throw error;
      }
    }

    if (session == null) {
      throw const SessionException('세션 정보를 찾을 수 없습니다.');
    }

    final user = await ref.read(authViewModelProvider.future);
    if (user == null) {
      throw const AuthException('사용자 정보를 찾을 수 없습니다.');
    }

    final composeSketchUseCase = ref.read(composeSketchUseCaseProvider);

    final sketchComposition = composeSketchUseCase.execute(
      missions: session.missions,
      character: user.selectedCharacter,
    );

    final simplifiedPoints = await PolylineUtils.simplifyLocationPoints(
      session.pathPoints,
    );
    final routePolyline = PolylineUtils.encodePolyline(simplifiedPoints);

    final sketchRenderer = ref.read(sketchImageRendererProvider);
    final sketchBytes = await sketchRenderer.renderSketch(
      composition: sketchComposition,
    );

    SessionResult? sessionResult;
    String? sketchImageUrl;

    if (sketchBytes != null && sketchBytes.isNotEmpty) {
      final completeSessionUseCase = ref.read(completeSessionUseCaseProvider);
      final saveResult = await completeSessionUseCase.execute(
        sessionId: session.id,
        sketchComposition: sketchComposition,
        sketchBytes: sketchBytes,
        routePolyline: routePolyline,
      );

      switch (saveResult) {
        case Ok(:final value):
          sessionResult = value;
          sketchImageUrl = value.resultSketchImageUrl;
        case Error():
          sessionResult = null;
      }

      return SessionResultState(
        session: session.copyWith(status: SessionStatus.completed),
        sessionResult: sessionResult,
        character: user.selectedCharacter,
        sketchComposition: sketchComposition,
        sketchBytes: sketchBytes,
        sketchImageUrl: sketchImageUrl,
      );
    }

    return SessionResultState(
      session: session,
      character: user.selectedCharacter,
      sketchComposition: sketchComposition,
    );
  }

  /// 렌더링된 스케치 이미지([sketchBytes])와 단순화된 경로를 묶어 세션 완료 결과를 저장합니다.
  Future<Result<SessionResult>> completeAndSaveSession({
    required Uint8List sketchBytes,
  }) async {
    final current = state.value;
    if (current == null) {
      return const Result.error(SessionException('세션 정보가 없습니다.'));
    }

    state = AsyncData(current.copyWith(isSubmitting: true));

    try {
      final simplifiedPoints = await PolylineUtils.simplifyLocationPoints(
        current.session.pathPoints,
      );
      if (!ref.mounted) {
        return const Result.error(SessionException('세션 결과 저장이 취소되었습니다.'));
      }
      final routePolyline = PolylineUtils.encodePolyline(simplifiedPoints);

      final completeSessionUseCase = ref.read(completeSessionUseCaseProvider);
      final result = await completeSessionUseCase.execute(
        sessionId: current.session.id,
        sketchComposition: current.sketchComposition,
        sketchBytes: sketchBytes,
        routePolyline: routePolyline,
      );
      if (!ref.mounted) {
        return result;
      }

      state = AsyncData(current.copyWith(isSubmitting: false));
      return result;
    } catch (exception) {
      if (ref.mounted) {
        state = AsyncData(current.copyWith(isSubmitting: false));
      }
      return Result.error(
        SessionException('세션 결과 저장 중 오류가 발생했습니다.', cause: exception),
      );
    }
  }

  /// 렌더링된 스케치 이미지 바이트([bytes])를 기기 사진 보관함에 저장합니다.
  Future<Result<void>> saveSketchImage({required Uint8List bytes}) async {
    try {
      final fileName = 'MoveSketch_${DateTime.now().formattedFileTimestamp}';
      await Gal.putImageBytes(bytes, album: 'MoveSketch', name: fileName);

      return const Result.ok(null);
    } on GalException catch (e) {
      final message = switch (e.type) {
        GalExceptionType.permissionDenied =>
          '사진 보관함 접근 권한이 거부되었습니다. 설정에서 권한을 허용해 주세요.',
        GalExceptionType.notEnoughSpace => '기기 저장 공간이 부족합니다.',
        _ => '스케치 이미지를 앨범에 저장하지 못했습니다.',
      };

      return Result.error(SessionException(message, cause: e));
    } catch (e) {
      return Result.error(
        SessionException('스케치 이미지 저장 중 오류가 발생했습니다.', cause: e),
      );
    }
  }

  /// 오프라인 대기 상태인 세션 결과의 원격 서버 업로드를 수동으로 재시도합니다.
  Future<Result<SessionResult>> retrySync() async {
    final current = state.value;

    if (current == null) {
      return const Result.error(SessionException('세션 정보가 없습니다.'));
    }

    state = AsyncData(
      current.copyWith(
        isSubmitting: true,
        sessionResult: current.sessionResult?.copyWith(
          syncStatus: SyncStatus.syncing,
        ),
      ),
    );

    final sketchBytes = current.sketchBytes ?? Uint8List(0);

    final offlineSessionRepository = ref.read(offlineSessionRepositoryProvider);

    try {
      final sessionResultRepository = ref.read(sessionResultRepositoryProvider);

      final saveResult = await sessionResultRepository
          .saveResult(result: current.sessionResult!, sketchBytes: sketchBytes)
          .timeout(const Duration(seconds: 15));
      if (!ref.mounted) {
        return saveResult;
      }
      switch (saveResult) {
        case Ok(:final value):
          final syncedResult = value.copyWith(syncStatus: SyncStatus.synced);
          state = AsyncData(
            current.copyWith(
              sessionResult: syncedResult,
              sketchImageUrl: syncedResult.resultSketchImageUrl,
              isSubmitting: false,
            ),
          );

          final sessionRepository = ref.read(sessionRepositoryProvider);
          await sessionRepository.discardSession(current.session.id);

          await offlineSessionRepository.deletePendingSession(
            current.session.id,
          );

          return Result.ok(syncedResult);
        case Error():
          state = AsyncData(
            current.copyWith(
              sessionResult: current.sessionResult?.copyWith(
                syncStatus: SyncStatus.syncFailed,
              ),
              isSubmitting: false,
            ),
          );

          await offlineSessionRepository.updateSyncStatus(
            sessionId: current.session.id,
            status: SyncStatus.syncFailed,
            lastAttemptedAt: DateTime.now(),
            incrementRetry: true,
          );

          return saveResult;
      }
    } catch (_) {
      if (ref.mounted) {
        state = AsyncData(
          current.copyWith(
            sessionResult: current.sessionResult?.copyWith(
              syncStatus: SyncStatus.syncFailed,
            ),
            isSubmitting: false,
          ),
        );
      }

      await offlineSessionRepository.updateSyncStatus(
        sessionId: current.session.id,
        status: SyncStatus.syncFailed,
        lastAttemptedAt: DateTime.now(),
        incrementRetry: true,
      );

      return const Result.error(NetworkException('서버 연결 시간 초과'));
    }
  }
}

/// 세션 ID([sessionId])별 [SessionResultViewModel] 상태를 제공하는 자동 해제 패밀리 [AsyncNotifierProvider].
final sessionResultViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<SessionResultViewModel, SessionResultState, String>(
      (sessionId) => SessionResultViewModel(sessionId),
    );
