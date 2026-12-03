import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_logical_size/flutter_logical_size.dart';
import 'package:flutter_test/flutter_test.dart';

import '../example/main.dart' as example;

/// 覆盖设计稿换算、输入校验及设备窗口变化。
void main() {
  test('1× 设计稿保留逻辑尺寸和小数精度', () {
    LogicalSize.initialize(designSize: const Size(375, 812));

    expect(LogicalSize.logicalDesignSize, const Size(375, 812));
    expect(50.w, 50);
    expect(80.h, 80);
    expect(14.sp, 14);
    expect(2.25.w, 2.25);
    expect((-2.5).h, -2.5);
    expect(0.sp, 0);
  });

  test('高倍率设计稿按导出倍率还原逻辑尺寸', () {
    LogicalSize.initialize(
      designSize: const Size(750, 1624),
      designPixelRatio: 2,
    );

    expect(LogicalSize.logicalDesignSize, const Size(375, 812));
    expect(100.w, 50);
    expect(160.h, 80);
    expect(28.sp, 14);
  });

  test('拒绝无效的尺寸和倍率并保留有效配置', () {
    LogicalSize.initialize(
      designSize: const Size(750, 1624),
      designPixelRatio: 2,
    );

    // 逐一检查任意一边非法时是否被拒绝。
    for (final invalidSize in const [
      Size(0, 812),
      Size(375, -1),
      Size(double.infinity, 812),
      Size(375, double.nan),
    ]) {
      expect(
        () => LogicalSize.initialize(designSize: invalidSize),
        throwsArgumentError,
      );
    }

    // 非法倍率不能覆盖已生效的双倍稿配置。
    for (final invalidRatio in const [0.0, -1.0, double.infinity, double.nan]) {
      expect(
        () => LogicalSize.initialize(
          designSize: const Size(375, 812),
          designPixelRatio: invalidRatio,
        ),
        throwsArgumentError,
      );
    }

    expect(LogicalSize.logicalDesignSize, const Size(375, 812));
    expect(100.w, 50);
  });

  testWidgets('已挂载按钮在折叠、展开、旋转和平板窗口中保持尺寸', (
    tester,
  ) async {
    // 还原测试窗口，避免影响其他组件测试。
    addTearDown(tester.view.reset);
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.8;

    // 用真实示例入口挂载界面，随后持续更新同一个窗口。
    LogicalSize.initialize(designSize: const Size(375, 812));
    await tester.pumpWidget(const example.ExampleApp());

    // 示例中要持续测量的按钮及其实际排版文本。
    final button = find.byType(FilledButton);
    final label = find.descendant(of: button, matching: find.byType(RichText));

    // 保留同一个按钮实例，验证窗口改变时没有重新挂载。
    final mountedButton = tester.element(button);

    // 模拟窄外屏、内屏、横屏、折回及平板，覆盖不同物理像素密度。
    const windows = [
      (size: Size(360, 800), dpr: 3.0, hasHinge: false),
      (size: Size(744, 860), dpr: 2.5, hasHinge: true),
      (size: Size(860, 744), dpr: 2.5, hasHinge: true),
      (size: Size(360, 800), dpr: 3.0, hasHinge: false),
      (size: Size(1024, 1366), dpr: 2.0, hasHinge: false),
    ];
    for (final (:size, :dpr, :hasHinge) in windows) {
      tester.view.devicePixelRatio = dpr;
      tester.view.physicalSize = size * dpr;
      tester.view.displayFeatures = hasHinge
          ? [
              ui.DisplayFeature(
                bounds: Rect.fromLTWH(0, 0, 20, size.height),
                type: ui.DisplayFeatureType.hinge,
                state: ui.DisplayFeatureState.postureHalfOpened,
              ),
            ]
          : [];
      await tester.pumpAndSettle();

      expect(tester.element(button), same(mountedButton));
      expect(tester.getSize(button), const Size(50, 80));

      // 实际排版的字号在系统缩放打开时也保持为 14。
      final paragraph = tester.widget<RichText>(label);
      expect(paragraph.text.style?.fontSize, 14);
      expect(paragraph.textScaler.scale(14), 14);
      expect(LogicalSize.toPhysicalPixels(50, mountedButton), 50 * dpr);
      expect(tester.takeException(), isNull);
    }
  });
}
