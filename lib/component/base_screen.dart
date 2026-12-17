import 'dart:io';

import 'package:flutter/material.dart';

import '../core.dart';

part 'navigation/base_screen_mixin.dart';

abstract class BaseScreenState<S extends StatefulWidget> extends BaseState<S>
    with BaseScreenMixin {
  Future<bool> onBackPressed(BuildContext context) async {
    context.popScreen();
    return false;
  }

  void onBackPressedIOS() {}

  @override
  Widget build(BuildContext context) {
    CrashlyticsLogger.logError(runtimeType.toString());
    var popped = false;
    return PopScope(
        onPopInvokedWithResult: (didPop, result) async {
          if (Platform.isIOS && didPop) {
            onBackPressedIOS();
            return;
          }
          if (didPop || popped) return;
          popped = true;
          final r = await onBackPressed(context);
          if (r && context.mounted) {
            context.popScreen();
            return;
          }
          // Không pop (vd `onBackPressed` hiện hộp "bỏ thay đổi?" và người dùng
          // bấm Huỷ) → NHẢ cờ để lần bấm back sau vẫn vào được `onBackPressed`.
          // `popped` chỉ là chốt chống-tái-nhập trong lúc `await`, không phải cờ
          // một-lần: trước đây nó latch mãi nên back lần 2 im lặng không làm gì.
          popped = false;
        },
        canPop: canPop,
        child: onBuild(context));
  }

  Widget onBuild(BuildContext context);
}

abstract class BaseScreen extends StatelessWidget with BaseScreenMixin {
  const BaseScreen({super.key});

  Future<bool> onBackPressed(BuildContext context) async {
    context.valid?.popScreen();
    return false;
  }

  void onBackPressedIOS(BuildContext context) {}

  @override
  Widget build(BuildContext context) {
    var popped = false;
    return PopScope(
        canPop: canPop,
        onPopInvokedWithResult: (didPop, result) async {
          if (Platform.isIOS && didPop) {
            onBackPressedIOS(context);
            return;
          }
          if (didPop || popped) return;
          popped = true;
          final r = await onBackPressed(context);
          if (r && context.mounted) {
            context.popScreen();
            return;
          }
          // Xem ghi chú ở `BaseScreenState`: nhả cờ khi KHÔNG pop, nếu không thì
          // back lần thứ hai bị bỏ qua.
          popped = false;
        },
        child: onBuild(context));
  }

  Widget onBuild(BuildContext context);
}

class ScreenTemplate extends StatelessWidget {
  final Widget child;

  final List<Widget> additionBackground;

  final Color backgroundColor;

  /// `false` ⇒ không chừa vùng thanh home ở đáy: nội dung chạy tới mép dưới,
  /// màn tự đệm bằng `MediaQuery.paddingOf(context).bottom` (danh sách cuộn
  /// cộng vào đệm đáy, nút ghim đáy bọc `SafeArea(top: false)`).
  final bool safeAreaBottom;

  const ScreenTemplate(
      {super.key,
      required this.child,
      this.additionBackground = const [],
      this.backgroundColor = Colors.white,
      this.safeAreaBottom = true});

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Positioned.fill(
        child: Container(
          color: backgroundColor,
        ),
      ),
      ...additionBackground,
      SafeArea(bottom: safeAreaBottom, child: child),
    ]);
  }
}
