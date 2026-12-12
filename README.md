# Ceromis UI

Flutter 组件库。首个组件 **GlassNavBar** 是一个浮动玻璃导航栏，支持点击切换、按压放大、拖动选中和松手回弹。

![在两个标签之间拖动玻璃导航栏](docs/navigation.png)

## 接入

将以下依赖添加到应用的 `pubspec.yaml`，运行 `flutter pub get` 并完整重启应用。包内已声明着色器，Android 插件自动注册，不需要修改宿主 Activity。

```yaml
dependencies:
  ceromis_ui:
    git:
      url: https://github.com/Ceromis/ceromis_ui.git
      ref: v0.1.0
```

把下面的页面设为 `MaterialApp.home` 即可试用。

```dart
import 'package:ceromis_ui/ceromis_ui.dart';
import 'package:flutter/material.dart';

class Demo extends StatefulWidget {
  const Demo({super.key});

  @override
  State<Demo> createState() => _DemoState();
}

class _DemoState extends State<Demo> {
  int page = 0;
  static const tabs = [
    (Icons.home_rounded, '首页'),
    (Icons.explore_rounded, '探索'),
    (Icons.favorite_rounded, '收藏'),
    (Icons.settings_rounded, '设置'),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: Center(child: Text(tabs[page].$2)),
    bottomNavigationBar: GlassNavBar(
      items: [
        for (var i = 0; i < tabs.length; i++)
          GlassNavItem(
            icon: tabs[i].$1,
            label: tabs[i].$2,
            selected: page == i,
            onTap: () => setState(() => page = i),
          ),
      ],
    ),
  );
}
```

## 交互与布局

- 由父组件管理当前页，保持一项 `selected: true`。点击或拖动松手后触发对应项的 `onTap`，取消拖动时恢复原选项。
- 把导航栏直接放在全屏 `Scaffold.bottomNavigationBar`。开启 `extendBody`，让背景延伸到玻璃下方。组件已处理底部安全区，无需再嵌套一层 SafeArea。
- 传入 `lensColor` 可设置按压时镜片内的图标和文字颜色。将 `enableTilt` 设为 `false` 可固定光源方向。
- Android 使用重力传感器或加速度计控制高光。应用进入后台或组件销毁时停止监听。没有可用传感器时使用静态光源。
- 支持着色器滤镜时，背景和标签分别折射。其他渲染后端使用模糊和缩放。当前验证平台为 Android，未验证其他平台。

## 本地开发

使用 Flutter 3.47.5、JDK 17 和 Android SDK 36 开发。示例提供明暗主题和倾斜高光开关。

```sh
flutter pub get
flutter analyze
flutter test
cd example
flutter test
flutter run
```

查看 [示例源码](example/lib/main.dart) 和 [更新记录](CHANGELOG.md)。

## 来源与许可

导航栏从 [AdGuard Home Manager (Mod)](https://github.com/liuzq2002/adguard-home-manager-mod/commit/1e7630e) 独立提取，移除了宿主应用依赖。交互设计参考 [SukiSU](https://github.com/SukiSU-Nova/SukiSU-Nova) 和 [AndroidLiquidGlass](https://github.com/Kyant0/AndroidLiquidGlass)。采用 [Apache-2.0](LICENSE)，版权与修改说明见 [NOTICE](NOTICE)。
