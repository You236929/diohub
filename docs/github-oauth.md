# GitHub OAuth 配置（DioHub fork）

App 不再把凭据提交进仓库：`lib/app/keys.dart` 只是读取编译期注入的值。

```dart
class PrivateKeys {
  static const String clientID = String.fromEnvironment('GITHUB_CLIENT_ID');
  static const String clientSecret = String.fromEnvironment('GITHUB_CLIENT_SECRET');
  static const String redirectUri = String.fromEnvironment(
    'OAUTH_REDIRECT_URI',
    defaultValue: 'auth.felix.diohub://login-callback',
  );
}
```

## 1. 新建 OAuth App

GitHub → Settings → Developer settings → **OAuth Apps** → New OAuth App：

| 字段 | 值 |
| --- | --- |
| Application name | DioHub |
| Homepage URL | https://github.com/You236929/diohub |
| Authorization callback URL | `auth.felix.diohub://login-callback` |

创建后勾选 **Enable Device Flow**（设备码登录也走同一个 client id，不需要 secret）。

记下 **Client ID**，再点 **Generate a new client secret** 得到 **Client Secret**（只显示一次）。

## 2. 配置到仓库

两种方式，二选一：

- 仓库 secrets（推荐，push 触发的构建也能用）：

```bash
gh secret set GITHUB_CLIENT_ID     --repo You236929/diohub --body "Iv1.xxxxxxxx"
gh secret set GITHUB_CLIENT_SECRET --repo You236929/diohub --body "xxxxxxxx"
```

- 手动触发时临时传入：Actions → my-test-build → Run workflow，填 `client_id` / `client_secret`。
  这两项优先于 secrets。

## 3. 构建时注入

工作流在 `flutter build apk` 上追加：

```bash
--dart-define=GITHUB_CLIENT_ID="$GITHUB_CLIENT_ID" \
--dart-define=GITHUB_CLIENT_SECRET="$GITHUB_CLIENT_SECRET"
```

本地构建同理；不传时 `PrivateKeys.isConfigured == false`，OAuth 代码会抛出明确的「未配置」异常，而不是 `PlatformException(client ID cannot be null or empty)`。

## 4. 回调地址

AppAuth 回调使用 `auth.felix.diohub://login-callback`（`android/app/build.gradle` 的 manifestPlaceholder `appAuthRedirectScheme = auth.felix.diohub`）。如果改了 applicationId 或 scheme，需要同时改 OAuth App 的 callback URL 和 `OAUTH_REDIRECT_URI`。
