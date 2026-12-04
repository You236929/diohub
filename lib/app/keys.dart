/// GitHub OAuth 应用凭据。
///
/// 不在仓库里保存真实值：构建时通过 `--dart-define` 注入，例如
/// ```
/// flutter build apk --release \
///   --dart-define=GITHUB_CLIENT_ID=Iv1.xxxx \
///   --dart-define=GITHUB_CLIENT_SECRET=xxxx
/// ```
/// CI 中由 `my-test-build.yml` 从仓库 secrets（或手动 dispatch 输入）传入。
class PrivateKeys {
  static const String clientID = String.fromEnvironment('GITHUB_CLIENT_ID');
  static const String clientSecret =
      String.fromEnvironment('GITHUB_CLIENT_SECRET');

  /// AppAuth 回调地址，必须与 GitHub OAuth App 里填的 Authorization callback URL 一致。
  static const String redirectUri = String.fromEnvironment(
    'OAUTH_REDIRECT_URI',
    defaultValue: 'auth.felix.diohub://login-callback',
  );

  static bool get isConfigured => clientID.isNotEmpty;
}
