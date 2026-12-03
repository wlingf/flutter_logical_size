import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_logical_size/flutter_logical_size.dart';
import 'package:flutter_test/flutter_test.dart';

/// 覆盖 iPad 自动识别、直接数值换算及窗口变化。
void main() {
  testWidgets('iPad 默认按安全宽度换算并避免与视口叠加', (tester) async {
    // 配置以 375 为基准的设计稿，iPad 窗口的安全逻辑宽度为 750。
    const design = Size(375, 812);
    const channel = MethodChannel('dev.fluttercommunity.plus/device_info');
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(1600, 2000);
    tester.view.viewPadding = const FakeViewPadding(left: 100);
    addTearDown(tester.view.reset);

    // 通道暂不可用时保持固定尺寸，下次初始化可以重试。
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'unavailable'),
    );
    await LogicalSize.initialize(designSize: design);
    expect(50.w, 50);

    // 统计原生调用次数，验证并发初始化复用同一次设备查询。
    var calls = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async {
        expect(call.method, 'getDeviceInfo');
        calls++;
        return {
          'name': 'iPad',
          'systemName': 'iPadOS',
          'systemVersion': '27.0',
          'model': 'iPad',
          'modelName': 'iPad Pro',
          'localizedModel': 'iPad',
          'freeDiskSize': 0,
          'totalDiskSize': 0,
          'isPhysicalDevice': false,
          'physicalRamSize': 0,
          'availableRamSize': 0,
          'isiOSAppOnMac': false,
          'isiOSAppOnVision': false,
          'utsname': {
            'sysname': 'Darwin',
            'nodename': 'simulator',
            'release': '',
            'version': '',
            'machine': 'arm64',
          },
        };
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    await Future.wait([
      LogicalSize.initialize(designSize: design),
      LogicalSize.initialize(designSize: design),
    ]);
    expect(calls, 1);
    expect(LogicalSize.logicalDesignSize, design);
    expect((50.w, 80.h, 8.r, 14.sp), (100.0, 160.0, 16.0, 28.0));

    // 验证旧版视口与新版尺寸扩展一起使用时只应用一次倍率。
    await tester.pumpWidget(
      MaterialApp(
        home: LogicalSizeViewport(
          child: LayoutBuilder(
            builder: (_, constraints) => Center(
              child: SizedBox.fromSize(
                size: Size(50.w, 80.h),
                child: Text('OK', style: TextStyle(fontSize: 14.sp)),
              ),
            ),
          ),
        ),
      ),
    );
    final label = find.text('OK');
    final element = tester.element(label);
    expect(tester.getSize(label), const Size(100, 160));
    expect(tester.getRect(label).size, const Size(100, 160));
    expect(tester.widget<Text>(label).style!.fontSize, 28);
    expect(LogicalSize.toPhysicalPixels(50, element), 200);

    // 分屏缩窄后保留原始设计尺寸与相同元素。
    tester.view.physicalSize = const Size(640, 1500);
    tester.view.resetViewPadding();
    await tester.pumpAndSettle();
    expect(tester.element(label), same(element));
    expect(tester.getSize(label), const Size(50, 80));
    expect(tester.widget<Text>(label).style!.fontSize, 14);

    // 用户可在宽窗显式关闭默认缩放。
    tester.view.physicalSize = const Size(1500, 2000);
    await LogicalSize.initialize(designSize: design, scaleOnIPad: false);
    expect((50.w, 80.h, 8.r, 14.sp), (50.0, 80.0, 8.0, 14.0));
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));
}
