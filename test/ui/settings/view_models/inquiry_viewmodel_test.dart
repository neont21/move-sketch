import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:move_sketch/config/dependencies.dart';
import 'package:move_sketch/data/repositories/auth/auth_repository.dart';
import 'package:move_sketch/data/repositories/inquiry/inquiry_repository.dart';
import 'package:move_sketch/data/repositories/notification/push_notification_repository.dart';
import 'package:move_sketch/data/repositories/session/session_repository.dart';
import 'package:move_sketch/data/repositories/user/user_repository.dart';
import 'package:move_sketch/data/services/hardware/device_info_service.dart';
import 'package:move_sketch/domain/models/social/user.dart';
import 'package:move_sketch/domain/models/system/app_device_info.dart';
import 'package:move_sketch/domain/models/system/inquiry.dart';
import 'package:move_sketch/ui/settings/view_models/inquiry_viewmodel.dart';
import 'package:move_sketch/utils/exceptions.dart';
import 'package:move_sketch/utils/result.dart';

import '../../../helpers/firebase_test_helper.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockUserRepository extends Mock implements UserRepository {}

class MockPushNotificationRepository extends Mock
    implements PushNotificationRepository {}

class MockSessionRepository extends Mock implements SessionRepository {}

class MockDeviceInfoService extends Mock implements DeviceInfoService {}

class MockInquiryRepository extends Mock implements InquiryRepository {}

void main() {
  const imagePickerChannel = MethodChannel('plugins.flutter.io/image_picker');

  late MockAuthRepository mockAuthRepository;
  late MockUserRepository mockUserRepository;
  late MockPushNotificationRepository mockPushNotificationRepository;
  late MockSessionRepository mockSessionRepository;
  late MockDeviceInfoService mockDeviceInfoService;
  late MockInquiryRepository mockInquiryRepository;
  late Directory tempDir;
  late ProviderContainer container;

  const testDeviceInfo = AppDeviceInfo(
    deviceModel: 'Pixel 8',
    osVersion: 'Android 15',
    appVersion: 'v1.0.0 (1)',
  );

  final testUser = User(
    uid: 'user-1',
    username: 'runner01',
    email: 'runner01@example.com',
    nickname: '러너',
    createdAt: DateTime.utc(2026, 4, 1),
  );

  ProviderContainer createContainer() {
    return ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        authRepositoryProvider.overrideWithValue(mockAuthRepository),
        userRepositoryProvider.overrideWithValue(mockUserRepository),
        pushNotificationRepositoryProvider.overrideWithValue(
          mockPushNotificationRepository,
        ),
        sessionRepositoryProvider.overrideWithValue(mockSessionRepository),
        deviceInfoServiceProvider.overrideWithValue(mockDeviceInfoService),
        inquiryRepositoryProvider.overrideWithValue(mockInquiryRepository),
      ],
    );
  }

  setUpAll(() async {
    await setupFirebaseTestMocks();
    registerFallbackValue(
      Inquiry.create(deviceInfo: testDeviceInfo, content: 'fallback'),
    );
  });

  setUp(() async {
    mockAuthRepository = MockAuthRepository();
    mockUserRepository = MockUserRepository();
    mockPushNotificationRepository = MockPushNotificationRepository();
    mockSessionRepository = MockSessionRepository();
    mockDeviceInfoService = MockDeviceInfoService();
    mockInquiryRepository = MockInquiryRepository();
    tempDir = await Directory.systemTemp.createTemp('inquiry_vm_test_');

    when(
      () => mockAuthRepository.authStateChanges,
    ).thenAnswer((_) => const Stream.empty());
    when(() => mockAuthRepository.currentUid).thenReturn('user-1');
    when(
      () => mockUserRepository.getCurrentUserProfile(),
    ).thenAnswer((_) async => Result.ok(testUser));
    when(
      () => mockPushNotificationRepository.initializePushNotifications(any()),
    ).thenAnswer((_) async => const Result.ok(null));
    when(
      () => mockPushNotificationRepository.onMessage,
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => mockPushNotificationRepository.onMessageOpenedApp,
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => mockPushNotificationRepository.getInitialMessage(),
    ).thenAnswer((_) async => null);
    when(
      () => mockDeviceInfoService.getDeviceInfo(),
    ).thenAnswer((_) async => testDeviceInfo);

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(imagePickerChannel, (_) async => null);

    container = createContainer();
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(imagePickerChannel, null);
    container.dispose();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('기기 정보 로드', () {
    test('초기 빌드 시 기기 정보를 비동기로 수집해 상태에 반영한다', () async {
      final sub = container.listen(inquiryViewModelProvider, (_, _) {});
      expect(sub.read().isLoadingDeviceInfo, isTrue);

      await pumpEventQueue();
      final loaded = sub.read();
      expect(loaded.isLoadingDeviceInfo, isFalse);
      expect(loaded.deviceInfo, testDeviceInfo);
      sub.close();
    });

    test('기기 정보 수집 실패 시 Unknown 기본값으로 폴백한다', () async {
      when(
            () => mockDeviceInfoService.getDeviceInfo(),
      ).thenAnswer((_) async => throw Exception('platform error'));

      final sub = container.listen(inquiryViewModelProvider, (_, _) {});
      await pumpEventQueue();

      final loaded = sub.read();
      expect(loaded.isLoadingDeviceInfo, isFalse);
      expect(loaded.deviceInfo?.deviceModel, 'Unknown Device');
      expect(loaded.deviceInfo?.osVersion, 'Unknown');
      expect(loaded.deviceInfo?.appVersion, '1.0.0');
      sub.close();
    });
  });

  group('이미지 첨부 검증 및 삭제', () {
    test('유효 이미지 첨부, 5MB 초과 차단, 최대 3장 제한 및 인덱스 삭제를 검증한다', () async {
      final smallFile = File('${tempDir.path}/small.png');
      await smallFile.writeAsBytes(Uint8List.fromList([1, 2, 3, 4]));

      final oversizedFile = File('${tempDir.path}/oversized.png');
      await oversizedFile.writeAsBytes(
        Uint8List(InquiryViewModel.maxImageSizeBytes + 1),
      );

      final sub = container.listen(inquiryViewModelProvider, (_, _) {});
      await pumpEventQueue();
      final notifier = container.read(inquiryViewModelProvider.notifier);

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            imagePickerChannel,
            (_) async => oversizedFile.path,
          );
      final oversizeResult = await notifier.pickImage();
      switch (oversizeResult) {
        case Ok<void>():
          fail('예상치 못한 Ok 결과');
        case Error<void>(:final error):
          expect(error, isA<ValidationException>());
      }
      expect(sub.read().attachedImages, isEmpty);

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            imagePickerChannel,
            (_) async => smallFile.path,
          );
      for (int count = 0; count < 3; count++) {
        final addResult = await notifier.pickImage();
        expect(addResult, isA<Ok<void>>());
      }
      expect(sub.read().attachedImages, hasLength(3));
      expect(sub.read().canAddMoreImages, isFalse);

      final limitResult = await notifier.pickImage();
      switch (limitResult) {
        case Ok<void>():
          fail('예상치 못한 Ok 결과');
        case Error<void>(:final error):
          expect(error, isA<ValidationException>());
      }

      notifier.removeImage(1);
      expect(sub.read().attachedImages, hasLength(2));
      notifier.removeImage(99);
      expect(sub.read().attachedImages, hasLength(2));
      sub.close();
    });
  });

  group('submitInquiry', () {
    test('기기 정보 로드 완료 전 제출하면 ValidationException을 반환한다', () async {
      final completer = Completer<AppDeviceInfo>();
      when(
        () => mockDeviceInfoService.getDeviceInfo(),
      ).thenAnswer((_) => completer.future);

      final sub = container.listen(inquiryViewModelProvider, (_, _) {});
      final result = await container
          .read(inquiryViewModelProvider.notifier)
          .submitInquiry(content: '문의 내용');

      switch (result) {
        case Ok<void>():
          fail('예상치 못한 Ok 결과');
        case Error<void>(:final error):
          expect(error, isA<ValidationException>());
      }

      completer.complete(testDeviceInfo);
      await pumpEventQueue();
      sub.close();
    });

    test('유효한 상태에서 제출 시 사용자 정보와 공백 제거 본문, 첨부 이미지를 저장소에 전달한다', () async {
      final smallFile = File('${tempDir.path}/attach.png');
      await smallFile.writeAsBytes(Uint8List.fromList([7, 8, 9]));
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            imagePickerChannel,
            (_) async => smallFile.path,
          );

      when(
        () => mockInquiryRepository.submitInquiry(
          any(),
          imageBytesList: any(named: 'imageBytesList'),
        ),
      ).thenAnswer((_) async => const Result.ok(null));

      final sub = container.listen(inquiryViewModelProvider, (_, _) {});
      await pumpEventQueue();
      final notifier = container.read(inquiryViewModelProvider.notifier);

      await notifier.pickImage();
      final result = await notifier.submitInquiry(content: '  지도 경로가 끊겨요  ');

      expect(result, isA<Ok<void>>());
      expect(sub.read().isSubmitting, isFalse);

      final captured = verify(
        () => mockInquiryRepository.submitInquiry(
          captureAny(),
          imageBytesList: captureAny(named: 'imageBytesList'),
        ),
      ).captured;

      final submittedInquiry = captured[0] as Inquiry;
      final submittedImages = captured[1] as List<Uint8List>;
      expect(submittedInquiry.content, '지도 경로가 끊겨요');
      expect(submittedInquiry.userId, 'user-1');
      expect(submittedInquiry.userEmail, 'runner01@example.com');
      expect(submittedInquiry.deviceInfo, testDeviceInfo);
      expect(submittedImages, hasLength(1));
      sub.close();
    });
  });
}
