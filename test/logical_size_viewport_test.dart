import 'package:flutter/material.dart';
import 'package:flutter_logical_size/flutter_logical_size.dart';
import 'package:flutter_test/flutter_test.dart';

/// 验证等比放大后的绘制、手势与窗口变化。
void main() {
  testWidgets('宽窗等比放大，旋转及窄窗切换保留组件与滚动位置', (tester) async {
    LogicalSize.initialize(designSize: const Size(375, 812));
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    tester.view.padding = const FakeViewPadding(top: 24);
    tester.view.viewPadding = tester.view.padding;
    addTearDown(tester.view.reset);

    // 用实际滚动位置和按钮点击验证缩放不重挂组件。
    final controller = ScrollController();
    addTearDown(controller.dispose);
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: LogicalSizeViewport(
          child: SafeArea(
            child: ListView(
              controller: controller,
              children: [
                Center(
                  child: SizedBox.fromSize(
                    size: Size(50.w, 80.h),
                    child: TextButton(
                      onPressed: () => taps++,
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                      child: Text('OK', style: TextStyle(fontSize: 14.sp)),
                    ),
                  ),
                ),
                const SizedBox(height: 1600),
              ],
            ),
          ),
        ),
      ),
    );

    // 从全局坐标测量绘制大小，确认子树仍保有原设计尺寸。
    final button = find.byType(TextButton);
    final label = find.text('OK');
    final buttonElement = tester.element(button);
    final labelSize = tester.getRect(label).size;
    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    controller.jumpTo(8);
    await tester.pump();

    // 宽窗、横放和窄分屏均使用当前约束。
    const windows = [
      (size: Size(750, 1000), scale: 2.0),
      (size: Size(1125, 750), scale: 3.0),
      (size: Size(320, 700), scale: 1.0),
    ];
    for (final (:size, :scale) in windows) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(tester.element(button), same(buttonElement));
      expect(tester.state<ScrollableState>(find.byType(Scrollable)),
          same(scrollable));
      expect(controller.offset, 8);
      expect(tester.getSize(button), const Size(50, 80));
      expect(tester.getRect(button).size, const Size(50, 80) * scale);
      expect(
          tester.getRect(label).width, closeTo(labelSize.width * scale, 0.01));
      expect(tester.getRect(label).height,
          closeTo(labelSize.height * scale, 0.01));
      expect(MediaQuery.devicePixelRatioOf(buttonElement), scale);
      expect(tester.getTopLeft(find.byType(ListView)).dy, closeTo(24, 0.01));
      // 点击缩放后的按钮位置，确认实际命中区域跟随画面。
      await tester.tap(button);
      await tester.pump();
    }
    expect(taps, windows.length);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('可关闭等比放大并在有界的松约束中铺满宽度', (tester) async {
    LogicalSize.initialize(
      designSize: const Size(750, 1624),
      designPixelRatio: 2,
    );

    /// 用 [enabled] 切换布局，同时保留同一棵子树。
    Widget viewport(bool enabled) => MaterialApp(
          home: Center(
            child: LogicalSizeViewport(
              enabled: enabled,
              child: Center(
                child: SizedBox(
                    key: const ValueKey('preview'),
                    width: 100.w,
                    height: 160.h),
              ),
            ),
          ),
        );

    // 松约束也应使用可用宽度；测试窗口默认为 800 × 600。
    await tester.pumpWidget(viewport(true));
    final preview = find.byKey(const ValueKey('preview'));
    final element = tester.element(preview);
    expect(tester.getRect(preview).width, closeTo(50 * 800 / 375, 0.01));

    // 动态关闭时恢复固定尺寸并保留子组件。
    await tester.pumpWidget(viewport(false));
    expect(tester.element(preview), same(element));
    expect(tester.getRect(preview).size, const Size(50, 80));
  });
}
