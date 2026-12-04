[English](README_en.md)

# hello_sud_flutter

演示通过 `sud_gi_plugin` 接入 SUDGI 3.0.0，支持 Android 和 iOS。

- Android 最低 API 26（Android 8.0），示例采用普通版 SUDGI 3.0.0。
- iOS 最低 15.0，使用 SUDGI 3.0.0。

## 本地运行

Demo 使用 pub.dev 正式发布的 [sud_gi_plugin 1.0.0](https://pub.dev/packages/sud_gi_plugin/versions/1.0.0)，在 `pubspec.yaml` 中固定版本：

```yaml
dependencies:
  sud_gi_plugin: 1.0.0
```

```sh
flutter pub get
flutter run -d <模拟器 ID>
```

## 接入与迁移

参见 [game_page.dart](lib/game_page.dart)：创建游戏视图、初始化 SDK、获取登录 code、加载游戏、处理回调及退出清理。

旧项目主要调整包名和类型：`SudGipPlugin` → `SUDGIPlugin`、`SudGipCfgPlugin` → `SUDGICfgPlugin`、`SudGIPFSMGameDelegate` → `SUDGIFSMGameDelegate`。`initSDK`、`initSDKWithEnv` 和游戏操作方法保持原有调用方式。

示例使用 `getSUDGIPlatformView2`，在 Android 上通过 Hybrid Composition 组合原生游戏视图与 Flutter 按钮。应用标识、游戏列表和环境选择保持原有约定；接入自己的应用时，请替换示例凭据并使用自己的登录服务。

## 原生依赖配置

- Android：`android/build.gradle.kts` 中的 `sudGiArtifact`，默认 `global.sud.gi:SUDGI:3.0.0`。
- iOS：`ios/Podfile` 中可配置 `SUD_GI_IOS_SDK_NAME` 和 `SUD_GI_IOS_SDK_VERSION`，默认 `SUDGI` / `3.0.0`。

[客户端文档](https://docs.sud.tech/zh-CN/app/Client3/)
