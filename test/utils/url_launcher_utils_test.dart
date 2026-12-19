import 'package:flutter_test/flutter_test.dart';
import 'package:move_sketch/utils/exceptions.dart';
import 'package:move_sketch/utils/result.dart';
import 'package:move_sketch/utils/url_launcher_utils.dart';

void main() {
  group('UrlLauncherUtils.openExternalUrl 스킴 검증', () {
    test(
      'javascript, data, file 등 비허용 스킴과 빈 호스트 URL을 ValidationException으로 거부한다',
      () async {
        for (final invalidUrl in [
          'javascript:alert(1)',
          'data:text/html,<script>alert(1)</script>',
          'file:///etc/passwd',
          'https://',
          'not a valid url',
        ]) {
          final result = await UrlLauncherUtils.openExternalUrl(invalidUrl);

          switch (result) {
            case Ok<void>():
              fail('허용되지 않아야 할 URL이 통과됨: $invalidUrl');
            case Error<void>(:final error):
              expect(error, isA<ValidationException>());
          }
        }
      },
    );
  });
}
