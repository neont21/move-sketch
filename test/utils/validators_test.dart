import 'package:flutter_test/flutter_test.dart';
import 'package:move_sketch/utils/validators.dart';

void main() {
  group('Validators.validateNickname', () {
    test('공백 및 10자 초과 입력을 거부하고 유효한 닉네임을 허용한다', () {
      expect(Validators.validateNickname(null), isNotNull);
      expect(Validators.validateNickname('   '), isNotNull);
      expect(Validators.validateNickname('일이삼사오육칠팔구십일'), isNotNull);
      expect(Validators.validateNickname('무브스케치'), isNull);
      expect(Validators.validateNickname('  runner  '), isNull);
    });
  });

  group('Validators.validateUsername', () {
    test('길이, 허용 문자, 예약 접두사 및 예약어를 검증한다', () {
      expect(Validators.validateUsername(null), isNotNull);
      expect(Validators.validateUsername('ab'), isNotNull);
      expect(Validators.validateUsername('a' * 21), isNotNull);
      expect(Validators.validateUsername('user-name'), isNotNull);
      expect(Validators.validateUsername('deleted_user'), isNotNull);
      expect(Validators.validateUsername('ADMIN_test'), isNotNull);
      expect(Validators.validateUsername('system_bot'), isNotNull);
      expect(Validators.validateUsername('admin'), isNotNull);
      expect(Validators.validateUsername('MoveSketch'), isNotNull);
      expect(Validators.validateUsername('runner_01'), isNull);
    });
  });

  group('Validators.validateEmail', () {
    test('이메일 형식 유효성을 검증한다', () {
      expect(Validators.validateEmail(null), isNotNull);
      expect(Validators.validateEmail(''), isNotNull);
      expect(Validators.validateEmail('invalid-email'), isNotNull);
      expect(Validators.validateEmail('user@domain'), isNotNull);
      expect(Validators.validateEmail('user@example.com'), isNull);
    });
  });

  group('Validators.validatePassword & validateConfirmPassword', () {
    test('비밀번호 길이·영문·숫자 조합 및 확인 일치 여부를 검증한다', () {
      expect(Validators.validatePassword(null), isNotNull);
      expect(Validators.validatePassword('short1'), isNotNull);
      expect(Validators.validatePassword('onlyletters'), isNotNull);
      expect(Validators.validatePassword('12345678'), isNotNull);
      expect(Validators.validatePassword('runner1234'), isNull);

      expect(Validators.validateConfirmPassword('', 'runner1234'), isNotNull);
      expect(
        Validators.validateConfirmPassword('different12', 'runner1234'),
        isNotNull,
      );
      expect(
        Validators.validateConfirmPassword('runner1234', 'runner1234'),
        isNull,
      );
    });
  });

  group('Validators.validateUrl & validateOptionalUrl', () {
    test('필수 URL과 선택 URL의 스킴 및 호스트 유효성을 검증한다', () {
      expect(Validators.validateUrl(null), isNotNull);
      expect(Validators.validateUrl('ftp://example.com'), isNotNull);
      expect(Validators.validateUrl('https://'), isNotNull);
      expect(Validators.validateUrl('https://example.com/app'), isNull);

      expect(Validators.validateOptionalUrl(null), isNull);
      expect(Validators.validateOptionalUrl('   '), isNull);
      expect(Validators.validateOptionalUrl('not-a-url'), isNotNull);
      expect(Validators.validateOptionalUrl('http://localhost:8080'), isNull);
    });
  });

  group('Validators.validateInquiryContent', () {
    test('문의 본문의 최소(10자) 및 최대(1,000자) 길이를 검증한다', () {
      expect(Validators.validateInquiryContent(null), isNotNull);
      expect(Validators.validateInquiryContent('짧은 문의'), isNotNull);
      expect(Validators.validateInquiryContent('가' * 1001), isNotNull);
      expect(Validators.validateInquiryContent('충분한 길이의 문의 본문입니다.'), isNull);
    });
  });
}
