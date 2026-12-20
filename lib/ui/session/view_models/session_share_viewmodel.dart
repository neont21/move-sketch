import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/enums/character_type.dart';
import '../../../domain/models/session/session_result.dart';
import '../../../domain/models/social/sketch_post.dart';
import '../../../domain/models/weather/weather_info.dart';
import '../../../utils/exceptions.dart';
import '../../../utils/result.dart';
import '../../auth/view_models/auth_viewmodel.dart';

/// 피드 공유·수정 화면의 세션 결과, 기존 게시물, 위치 태그, 날씨, 캡션 및 서명 옵션을 보관하는 불변 상태 모델입니다.
@immutable
final class SessionShareState {
  /// 공유 대상 운동 세션 결과.
  final SessionResult? sessionResult;

  /// 이미 피드에 공유된 기존 게시물 데이터.
  final SketchPost? existingPost;

  /// 게시물 작성자의 대표 캐릭터 유형.
  final CharacterType character;

  /// 출발지·경유지·도착지 순으로 정렬된 행정구역 위치 태그 3종.
  final List<String> locationTags;

  /// 사용자가 대표 위치로 선택한 [locationTags] 내 인덱스.
  final int locationIndex;

  /// 게시물에 첨부할 기상 정보.
  final WeatherInfo? weatherInfo;

  /// 사용자가 입력한 피드 캡션 문구.
  final String caption;

  /// 신규 게시물 작성이 아닌 기존 게시물 수정 모드인지 여부.
  final bool isEdit;

  /// 게시물 등록 또는 수정 요청 진행 중 여부.
  final bool isPublishing;

  /// 스케치 카드 위에 경로 폴리라인 서명 오버레이를 표시할지 여부.
  final bool useSignature;

  const SessionShareState({
    this.sessionResult,
    this.existingPost,
    this.locationTags = const ['위치 확인 중', '위치 확인 중', '위치 확인 중'],
    this.locationIndex = 0,
    this.character = CharacterType.bear,
    this.weatherInfo,
    this.caption = '',
    this.isEdit = false,
    this.isPublishing = false,
    this.useSignature = false,
  });

  SessionShareState copyWith({
    SessionResult? sessionResult,
    SketchPost? existingPost,
    CharacterType? character,
    List<String>? locationTags,
    int? locationIndex,
    WeatherInfo? weatherInfo,
    String? caption,
    bool? isEdit,
    bool? isPublishing,
    bool? useSignature,
  }) {
    return SessionShareState(
      sessionResult: sessionResult ?? this.sessionResult,
      existingPost: existingPost ?? this.existingPost,
      character: character ?? this.character,
      locationTags: locationTags ?? this.locationTags,
      locationIndex: locationIndex ?? this.locationIndex,
      weatherInfo: weatherInfo ?? this.weatherInfo,
      caption: caption ?? this.caption,
      isEdit: isEdit ?? this.isEdit,
      isPublishing: isPublishing ?? this.isPublishing,
      useSignature: useSignature ?? this.useSignature,
    );
  }
}

/// 운동 세션 결과의 피드 공유 및 기존 공유 게시물 편집을 담당하는 ViewModel입니다.
final class SessionShareViewModel extends AsyncNotifier<SessionShareState> {
  /// 공유 또는 수정 대상 세션 식별자.
  final String sessionId;

  SessionShareViewModel(this.sessionId);

  @override
  Future<SessionShareState> build() async {
    final sessionResultRepository = ref.read(sessionResultRepositoryProvider);
    final sketchPostRepository = ref.read(sketchPostRepositoryProvider);
    final geocodingRepository = ref.read(geocodingRepositoryProvider);
    final weatherRepository = ref.read(weatherRepositoryProvider);

    final (user, result, post) = await (
      ref.read(authViewModelProvider.future),
      sessionResultRepository.getResultById(sessionId),
      sketchPostRepository.getPostById(sessionId),
    ).wait;

    final character = user?.selectedCharacter ?? CharacterType.bear;

    final sessionResult = switch (result) {
      Ok(:final value) => value,
      Error() => null,
    };

    final sketchPost = switch (post) {
      Ok(:final value) => value,
      Error() => null,
    };

    if (sessionResult == null && sketchPost == null) {
      throw const SessionException('세션 결과 정보를 불러올 수 없습니다.');
    }

    final isEdit = sketchPost != null || (sessionResult?.isShared ?? false);

    List<String> locationTags;
    int selectedIndex = 0;

    if (sketchPost != null && sketchPost.locationTags.length == 3) {
      locationTags = sketchPost.locationTags;
      selectedIndex = sketchPost.locationIndex;
    } else if (sessionResult != null &&
        sessionResult.locationTags.length == 3 &&
        !sessionResult.locationTags.any((tag) => tag == '알 수 없는 위치')) {
      locationTags = sessionResult.locationTags;
    } else if (sessionResult != null) {
      locationTags = await geocodingRepository.resolveSessionLocationTags(
        start: sessionResult.startLocation,
        waypoint: sessionResult.waypoint,
        end: sessionResult.endLocation,
      );
    } else {
      locationTags = const ['알 수 없는 위치', '알 수 없는 위치', '알 수 없는 위치'];
    }

    WeatherInfo? weatherInfo = sketchPost?.weather;
    if (weatherInfo == null && sessionResult != null) {
      final weatherOutcome = await weatherRepository.getCurrentWeather(
        latitude: sessionResult.endLocation.latitude,
        longitude: sessionResult.endLocation.longitude,
      );
      if (weatherOutcome case Ok(:final value)) {
        weatherInfo = value;
      }
    }

    return SessionShareState(
      sessionResult: sessionResult,
      existingPost: sketchPost,
      character: character,
      locationTags: locationTags,
      locationIndex: selectedIndex,
      weatherInfo: weatherInfo,
      caption: sketchPost?.caption ?? '',
      isEdit: isEdit,
      useSignature: sketchPost?.useSignature ?? false,
    );
  }

  /// 대표 위치 태그 인덱스([index])를 선택합니다.
  void selectTag(int index) {
    state = state.whenData((current) => current.copyWith(locationIndex: index));
  }

  /// 피드 캡션 입력값([text])을 갱신합니다.
  void updateCaption(String text) {
    state = state.whenData((current) => current.copyWith(caption: text));
  }

  /// 경로 서명 오버레이 표시 여부([enabled])를 전환합니다.
  void toggleSignature(bool enabled) {
    state = state.whenData(
      (current) => current.copyWith(useSignature: enabled),
    );
  }

  /// 현재 상태([SessionShareState.isEdit])에 따라 게시물을 새로 공유하거나 기존 게시물을 수정합니다.
  Future<Result<void>> publishPost() async {
    final current = state.value;
    if (current == null || current.isPublishing) {
      return const Result.error(SessionException('처리 중입니다.'));
    }

    state = AsyncData(current.copyWith(isPublishing: true));

    try {
      final sketchPostRepository = ref.read(sketchPostRepositoryProvider);

      if (current.isEdit) {
        final updateResult = await sketchPostRepository.updatePost(
          sketchId: sessionId,
          caption: current.caption,
          locationIndex: current.locationIndex,
          weather: current.weatherInfo,
          useSignature: current.useSignature,
          routePolyline:
              current.sessionResult?.routePolyline ??
              current.existingPost?.routePolyline,
        );
        if (ref.mounted) {
          state = AsyncData(current.copyWith(isPublishing: false));
        }

        return switch (updateResult) {
          Ok() => const Result.ok(null),
          Error(:final error) => Result.error(error),
        };
      } else {
        final user = await ref.read(authViewModelProvider.future);
        if (!ref.mounted) {
          return const Result.error(SessionException('피드 등록이 취소되었습니다.'));
        }
        if (user == null) {
          state = AsyncData(current.copyWith(isPublishing: false));
          return const Result.error(AuthException('사용자 정보를 찾을 수 없습니다.'));
        }

        final sessionResult = current.sessionResult;
        if (sessionResult == null) {
          state = AsyncData(current.copyWith(isPublishing: false));
          return const Result.error(SessionException('세션 결과 데이터가 없습니다.'));
        }

        final post = SketchPost(
          id: sessionResult.id,
          authorId: user.uid,
          author: user.toSummary(),
          sketchUrl: sessionResult.resultSketchImageUrl ?? '',
          caption: current.caption.trim().isEmpty
              ? null
              : current.caption.trim(),
          locationTags: current.locationTags,
          locationIndex: current.locationIndex,
          weather: current.weatherInfo,
          activityType: sessionResult.activityType,
          useSignature: current.useSignature,
          routePolyline: sessionResult.routePolyline,
          createdAt: DateTime.now(),
        );

        final createResult = await sketchPostRepository.createPost(post);
        if (!ref.mounted) {
          return createResult;
        }
        switch (createResult) {
          case Ok():
            final sessionResultRepository = ref.read(
              sessionResultRepositoryProvider,
            );
            await sessionResultRepository.updateShareStatus(
              sessionId: sessionResult.id,
              isShared: true,
            );
            if (ref.mounted) {
              state = AsyncData(current.copyWith(isPublishing: false));
            }
            return const Result.ok(null);
          case Error(:final error):
            state = AsyncData(current.copyWith(isPublishing: false));
            return Result.error(error);
        }
      }
    } catch (exception) {
      if (ref.mounted) {
        state = AsyncData(current.copyWith(isPublishing: false));
      }
      return Result.error(
        SessionException('피드 등록 중 오류가 발생했습니다.', cause: exception),
      );
    }
  }
}

/// 세션 ID([sessionId])별 [SessionShareViewModel] 상태를 제공하는 자동 해제 패밀리 [AsyncNotifierProvider].
final sessionShareViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<SessionShareViewModel, SessionShareState, String>(
      (sessionId) => SessionShareViewModel(sessionId),
    );
