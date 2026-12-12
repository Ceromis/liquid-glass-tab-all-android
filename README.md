# Liquid Glass Tab All Android

**面向大多数 Android 手机的 Flutter 液态玻璃 Tab 栏。** 支持 Android 7.0（API 24）及以上，接入普通 Flutter 应用即可使用，无需 Root，也不依赖某个品牌的系统界面。

按住底栏，选中项会鼓起成透明水滴。左右拖动时，镜片会放大并折射经过的图标和文字。松手后，水滴回弹到目标标签。下图是示例应用在两个标签之间拖动时的截图。

![液态玻璃 Tab 栏拖动效果](docs/navigation.png)

## Android 兼容性

系统版本决定最低安装条件，实际玻璃效果还取决于 Flutter 渲染后端和设备传感器。

| 设备或运行条件 | 能看到的效果 |
| --- | --- |
| Android 7.0+，渲染后端支持 `ImageFilter.shader` | 水滴形变、背景折射、图标与文字放大、边缘色散 |
| Android 7.0+，渲染后端不支持着色器滤镜 | 自动使用背景模糊和图标缩放，保留点击、拖动和弹性回弹 |
| 有重力传感器或加速度计 | 倾斜手机时边缘高光随方向变化，优先使用重力传感器 |
| 无可用传感器，或关闭 `enableTilt` | 使用固定方向高光，触控交互不受影响 |
| Android 7.0 以下 | 低于插件最低 SDK 要求，不支持 |

**架构支持** · 示例 APK 已打包 arm64-v8a、armeabi-v7a 和 x86_64。接入项目的实际架构取决于宿主应用的构建配置。

**验证范围** · 在 Android 15（API 35）x86_64 模拟器上运行了示例，验证了拖动与折射。尚未逐一实测所有 Android 版本、厂商 ROM 或 GPU。该组件用于 Flutter 应用内的底部导航，不能替换系统导航条。

## 接入

开发环境要求 Flutter 3.38.0+、Dart 3.10+。将以下依赖添加到应用的 `pubspec.yaml`，运行 `flutter pub get` 并完整重启应用。包内已声明着色器，Android 插件自动注册，不需要修改宿主 Activity。

```yaml
dependencies:
  liquid_glass_tab_all_android:
    git:
      url: https://github.com/Ceromis/liquid-glass-tab-all-android.git
      ref: v0.1.0
```

把下面的页面设为 `MaterialApp.home` 即可试用。

```dart
import 'package:liquid_glass_tab_all_android/liquid_glass_tab_all_android.dart';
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
