import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../routing/routes.dart';
import '../../../utils/exceptions.dart';
import '../../../utils/result.dart';
import '../../../utils/url_launcher_utils.dart';
import '../../../utils/validators.dart';
import '../../core/widgets/labeled_text_form_field.dart';
import '../../core/widgets/responsive_container.dart';
import '../view_models/auth_viewmodel.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nicknameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _passwordCheckController;

  bool _showPassword = false;
  bool _showCheckPassword = false;
  bool _agree = false;

  @override
  void initState() {
    super.initState();

    _nicknameController = TextEditingController();
    _usernameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _passwordCheckController = TextEditingController();
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _passwordCheckController.dispose();

    super.dispose();
  }

  Future<void> _handleSignup() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (!_agree) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('이용약관에 동의해 주세요.')));
      return;
    }

    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    FocusScope.of(context).unfocus();

    final result = await ref
        .read(authViewModelProvider.notifier)
        .signUp(
          username: _usernameController.text.trim().toLowerCase(),
          nickname: _nicknameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

    if (!mounted) {
      return;
    }

    switch (result) {
      case Ok():
        final email = _emailController.text.trim();

        context.go(Routes.signupComplete, extra: email);
      case Error(:final error):
        final errorMessage = error is AppException
            ? error.message
            : '회원가입 중 오류가 발생했습니다.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: colorScheme.error,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    final authState = ref.watch(authViewModelProvider);
    final bool isLoading = authState.isLoading;

    return Scaffold(
      appBar: AppBar(title: Text('계정 만들기')),
      body: SafeArea(
        top: false,
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(20),
            child: ResponsiveContainer.form(
              child: Form(
                key: _formKey,
                child: Column(
                  spacing: 20,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LabeledTextFormField(
                      labelText: '닉네임',
                      hintText: '친구에게 보일 이름을 10자 이내로 입력해 주세요',
                      controller: _nicknameController,
                      textInputAction: TextInputAction.next,
                      enabled: !isLoading,
                      maxLength: 10,
                      autoValidateMode: AutovalidateMode.onUserInteraction,
                      validator: Validators.validateNickname,
                    ),
                    LabeledTextFormField(
                      labelText: '아이디',
                      hintText: '로그인에 사용할 아이디 (변경 불가)',
                      controller: _usernameController,
                      textInputAction: TextInputAction.next,
                      enabled: !isLoading,
                      autoValidateMode: AutovalidateMode.onUserInteraction,
                      validator: Validators.validateUsername,
                    ),
                    LabeledTextFormField(
                      inputType: TextInputType.emailAddress,
                      labelText: '이메일',
                      hintText: '계정 인증에 사용할 이메일을 입력해 주세요',
                      controller: _emailController,
                      textInputAction: TextInputAction.next,
                      enabled: !isLoading,
                      autoValidateMode: AutovalidateMode.onUserInteraction,
                      validator: Validators.validateEmail,
                    ),
                    LabeledTextFormField(
                      inputType: TextInputType.visiblePassword,
                      labelText: '비밀번호',
                      hintText: '영문과 숫자를 섞어 8자 이상 입력해 주세요',
                      controller: _passwordController,
                      textInputAction: TextInputAction.next,
                      enabled: !isLoading,
                      showPassword: _showPassword,
                      toggleVisibility: () {
                        setState(() {
                          _showPassword = !_showPassword;
                        });
                      },
                      autoValidateMode: AutovalidateMode.onUserInteraction,
                      validator: Validators.validatePassword,
                    ),
                    LabeledTextFormField(
                      inputType: TextInputType.visiblePassword,
                      labelText: '비밀번호 확인',
                      hintText: '비밀번호를 다시 입력해 주세요',
                      controller: _passwordCheckController,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (value) {
                        if (!isLoading) {
                          _handleSignup();
                        }
                      },
                      enabled: !isLoading,
                      showPassword: _showCheckPassword,
                      toggleVisibility: () {
                        setState(() {
                          _showCheckPassword = !_showCheckPassword;
                        });
                      },
                      autoValidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) => Validators.validateConfirmPassword(
                        value,
                        _passwordController.text,
                      ),
                    ),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Checkbox(
                          value: _agree,
                          onChanged: (newValue) {
                            setState(() {
                              _agree = newValue ?? !_agree;
                            });
                          },
                        ),
                        GestureDetector(
                          onTap: () async {
                            final result =
                                await UrlLauncherUtils.openExternalUrl(
                                  UrlLauncherUtils.termsWebUrl,
                                  inApp: true,
                                );
                            if (!context.mounted) {
                              return;
                            }
                            switch (result) {
                              case Ok():
                                break;
                              case Error(:final error):
                                final String errorMessage =
                                    error is AppException
                                    ? error.message
                                    : '이용약관을 열 수 없습니다.';
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(errorMessage),
                                    backgroundColor: colorScheme.error,
                                  ),
                                );
                            }
                          },
                          child: Text(
                            '이용약관',
                            style: textTheme.labelMedium?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text('과 ', style: textTheme.labelMedium),
                        GestureDetector(
                          onTap: () async {
                            final result =
                                await UrlLauncherUtils.openExternalUrl(
                                  UrlLauncherUtils.privacyWebUrl,
                                  inApp: true,
                                );
                            if (!context.mounted) {
                              return;
                            }
                            switch (result) {
                              case Ok():
                                break;
                              case Error(:final error):
                                final String errorMessage =
                                    error is AppException
                                    ? error.message
                                    : '개인정보처리방침을 열 수 없습니다.';
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(errorMessage),
                                    backgroundColor: colorScheme.error,
                                  ),
                                );
                            }
                          },
                          child: Text(
                            '개인정보 처리 방침',
                            style: textTheme.labelMedium?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => _agree = !_agree),
                          child: Text(
                            '에 동의해요 (필수)',
                            style: textTheme.labelMedium,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: (_agree && !isLoading)
                            ? _handleSignup
                            : null,
                        child: isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text('가입하기'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
