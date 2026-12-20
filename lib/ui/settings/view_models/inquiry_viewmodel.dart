import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/system/app_device_info.dart';
import '../../../domain/models/system/inquiry.dart';
import '../../../utils/exceptions.dart';
import '../../../utils/result.dart';
import '../../auth/view_models/auth_viewmodel.dart';

/// 인앱 문의·제보 화면의 기기 메타데이터, 첨부 이미지 목록 및 전송 상태를 보관하는 불변 상태 모델입니다.
@immutable
final class InquiryState {
  /// 문의 본문과 함께 첨부할 단말기·앱 환경 정보.
  final AppDeviceInfo? deviceInfo;

  /// 기기 메타데이터 비동기 수집 진행 중 여부.
  final bool isLoadingDeviceInfo;

  /// 사용자가 첨부한 스크린샷 이미지 바이트 목록. (최대 3장)
  final List<Uint8List> attachedImages;

  /// 문의·제보 서버 업로드 진행 중 여부.
  final bool isSubmitting;

  const InquiryState({
    this.deviceInfo,
    this.isLoadingDeviceInfo = false,
    this.attachedImages = const [],
    this.isSubmitting = false,
  });

  /// 추가 이미지를 더 첨부할 수 있는지 여부.
  bool get canAddMoreImages => attachedImages.length < 3;

  InquiryState copyWith({
    AppDeviceInfo? deviceInfo,
    bool? isLoadingDeviceInfo,
    List<Uint8List>? attachedImages,
    bool? isSubmitting,
  }) {
    return InquiryState(
      deviceInfo: deviceInfo ?? this.deviceInfo,
      isLoadingDeviceInfo: isLoadingDeviceInfo ?? this.isLoadingDeviceInfo,
      attachedImages: attachedImages ?? this.attachedImages,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

/// 인앱 문의·버그 제보 화면의 기기 정보 수집, 이미지 첨부 검증 및 제보 접수를 담당하는 ViewModel입니다.
final class InquiryViewModel extends Notifier<InquiryState> {
  /// 첨부 가능한 최대 이미지 개수.
  static const int maxImageCount = 3;

  /// 이미지 한 장당 허용되는 최대 파일 크기. (5MB)
  static const int maxImageSizeBytes = 5 * 1024 * 1024;

  final _imagePicker = ImagePicker();

  // 단말기 OS, 모델명 및 앱 버전 메타데이터를 수집해 상태에 반영합니다. (실패 시 기본 Unknown 값 폴백)
  Future<void> _loadDeviceInfo() async {
    if (!ref.mounted) {
      return;
    }
    final deviceInfoService = ref.read(deviceInfoServiceProvider);

    try {
      final info = await deviceInfoService.getDeviceInfo();
      if (!ref.mounted) {
        return;
      }

      state = state.copyWith(deviceInfo: info, isLoadingDeviceInfo: false);
    } catch (_) {
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(
        deviceInfo: const AppDeviceInfo(
          osVersion: 'Unknown',
          deviceModel: 'Unknown Device',
          appVersion: '1.0.0',
        ),
        isLoadingDeviceInfo: false,
      );
    }
  }

  @override
  InquiryState build() {
    Future.microtask(_loadDeviceInfo);

    return const InquiryState(isLoadingDeviceInfo: true);
  }

  /// 갤러리에서 이미지를 선택해 최대 개수([maxImageCount]) 및 용량([maxImageSizeBytes])을 검증한 뒤 첨부 목록에 추가합니다.
  Future<Result<void>> pickImage() async {
    if (!state.canAddMoreImages) {
      return Result.error(
        ValidationException('이미지는 최대 $maxImageCount장까지 첨부할 수 있습니다.'),
      );
    }

    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (!ref.mounted || pickedFile == null) {
        return const Result.ok(null);
      }

      final Uint8List imageBytes = await pickedFile.readAsBytes();
      if (!ref.mounted) {
        return const Result.ok(null);
      }
      if (imageBytes.lengthInBytes > maxImageSizeBytes) {
        return Result.error(ValidationException('이미지 용량은 장당 5MB 이하여야 합니다.'));
      }

      final List<Uint8List> updated = [...state.attachedImages, imageBytes];

      state = state.copyWith(attachedImages: updated);
      return const Result.ok(null);
    } catch (exception) {
      return Result.error(
        ValidationException('이미지를 불러오는 중 오류가 발생했습니다.', cause: exception),
      );
    }
  }

  /// 첨부 이미지 목록에서 지정된 인덱스([index])의 이미지를 제거합니다.
  void removeImage(int index) {
    if (index < 0 || index >= state.attachedImages.length) {
      return;
    }
    final List<Uint8List> updated = [...state.attachedImages]..removeAt(index);
    state = state.copyWith(attachedImages: updated);
  }

  /// 기기 정보, 첨부 이미지 및 입력된 본문([content])을 묶어 서버에 문의·제보를 접수합니다.
  Future<Result<void>> submitInquiry({required String content}) async {
    final deviceInfo = state.deviceInfo;
    if (deviceInfo == null) {
      return const Result.error(
        ValidationException('기기 정보를 불러오는 중입니다. 잠시 후 다시 시도해 주세요.'),
      );
    }

    state = state.copyWith(isSubmitting: true);

    final currentUser = await ref.read(authViewModelProvider.future);
    if (!ref.mounted) {
      return const Result.ok(null);
    }
    final inquiry = Inquiry.create(
      deviceInfo: deviceInfo,
      content: content.trim(),
      userId: currentUser?.uid,
      userEmail: currentUser?.email,
    );

    final inquiryRepository = ref.read(inquiryRepositoryProvider);
    final result = await inquiryRepository.submitInquiry(
      inquiry,
      imageBytesList: state.attachedImages,
    );
    if (!ref.mounted) {
      return result;
    }

    state = state.copyWith(isSubmitting: false);

    return result;
  }
}

/// [InquiryViewModel] 상태를 제공하는 자동 해제 [NotifierProvider].
final inquiryViewModelProvider =
    NotifierProvider.autoDispose<InquiryViewModel, InquiryState>(() {
      return InquiryViewModel();
    });
