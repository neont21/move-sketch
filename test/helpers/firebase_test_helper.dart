import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Firebase Core Pigeon 메시지(`CoreFirebaseOptions`, `CoreInitializeResponse`)를 인코딩하기 위한 테스트 전용 코덱입니다.
class _FirebaseCoreTestPigeonCodec extends StandardMessageCodec {
  const _FirebaseCoreTestPigeonCodec();

  @override
  void writeValue(WriteBuffer buffer, Object? value) {
    if (value is _TestCoreFirebaseOptions) {
      buffer.putUint8(129);
      writeValue(buffer, value.encode());
    } else if (value is _TestCoreInitializeResponse) {
      buffer.putUint8(130);
      writeValue(buffer, value.encode());
    } else {
      super.writeValue(buffer, value);
    }
  }
}

class _TestCoreFirebaseOptions {
  const _TestCoreFirebaseOptions();

  List<Object?> encode() {
    return <Object?>[
      'test-api-key',
      '1:000000000000:android:0000000000000000',
      '000000000000',
      'move-sketch-test',
      null,
      null,
      null,
      null,
      null,
      null,
      null,
      null,
      null,
      null,
    ];
  }
}

class _TestCoreInitializeResponse {
  final String name;
  final _TestCoreFirebaseOptions options;
  final bool? isAutomaticDataCollectionEnabled;
  final Map<String?, Object?> pluginConstants;

  const _TestCoreInitializeResponse({
    required this.name,
    required this.options,
    required this.isAutomaticDataCollectionEnabled,
    required this.pluginConstants,
  });

  List<Object?> encode() {
    return <Object?>[
      name,
      options,
      isAutomaticDataCollectionEnabled,
      pluginConstants,
    ];
  }
}

/// 단위 테스트 환경에서 `Firebase.initializeApp()`과 `FirebaseCrashlytics.instance` 호출이
/// 플랫폼 채널 오류 없이 동작하도록 Pigeon 목 핸들러를 등록합니다.
Future<void> setupFirebaseTestMocks() async {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const coreCodec = _FirebaseCoreTestPigeonCodec();
  const standardCodec = StandardMessageCodec();

  const defaultResponse = _TestCoreInitializeResponse(
    name: '[DEFAULT]',
    options: _TestCoreFirebaseOptions(),
    isAutomaticDataCollectionEnabled: false,
    pluginConstants: <String?, Object?>{
      'plugins.flutter.io/firebase_crashlytics': <String, Object?>{
        'isCrashlyticsCollectionEnabled': false,
      },
    },
  );

  messenger.setMockMessageHandler(
    'dev.flutter.pigeon.firebase_core_platform_interface.FirebaseCoreHostApi.initializeCore',
    (ByteData? message) async {
      return coreCodec.encodeMessage(<Object?>[
        <Object?>[defaultResponse],
      ]);
    },
  );

  messenger.setMockMessageHandler(
    'dev.flutter.pigeon.firebase_core_platform_interface.FirebaseCoreHostApi.initializeApp',
    (ByteData? message) async {
      return coreCodec.encodeMessage(<Object?>[defaultResponse]);
    },
  );

  for (final voidChannel in const [
    'dev.flutter.pigeon.firebase_crashlytics_platform_interface.FirebaseCrashlyticsHostApi.log',
    'dev.flutter.pigeon.firebase_crashlytics_platform_interface.FirebaseCrashlyticsHostApi.recordError',
    'dev.flutter.pigeon.firebase_crashlytics_platform_interface.FirebaseCrashlyticsHostApi.setUserIdentifier',
    'dev.flutter.pigeon.firebase_crashlytics_platform_interface.FirebaseCrashlyticsHostApi.setCustomKey',
    'dev.flutter.pigeon.firebase_crashlytics_platform_interface.FirebaseCrashlyticsHostApi.sendUnsentReports',
    'dev.flutter.pigeon.firebase_crashlytics_platform_interface.FirebaseCrashlyticsHostApi.deleteUnsentReports',
  ]) {
    messenger.setMockMessageHandler(voidChannel, (ByteData? message) async {
      return standardCodec.encodeMessage(<Object?>[null]);
    });
  }

  for (final boolChannel in const [
    'dev.flutter.pigeon.firebase_crashlytics_platform_interface.FirebaseCrashlyticsHostApi.setCrashlyticsCollectionEnabled',
    'dev.flutter.pigeon.firebase_crashlytics_platform_interface.FirebaseCrashlyticsHostApi.checkForUnsentReports',
    'dev.flutter.pigeon.firebase_crashlytics_platform_interface.FirebaseCrashlyticsHostApi.didCrashOnPreviousExecution',
  ]) {
    messenger.setMockMessageHandler(boolChannel, (ByteData? message) async {
      return standardCodec.encodeMessage(<Object?>[false]);
    });
  }

  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp();
  }
}
