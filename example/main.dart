import 'package:flutter/material.dart';
import 'package:flutter_logical_size/flutter_logical_size.dart';

/// 识别设备类别后启动尺寸演示。
Future<void> main() async {
  await LogicalSize.initialize(designSize: const Size(375, 812));
  runApp(const ExampleApp());
}

/// 展示数字尺寸扩展如何跟随窗口与安全区变化。
class ExampleApp extends StatelessWidget {
  /// [key] 控制演示组件的标识。
  const ExampleApp({super.key});

  /// 在 [context] 对应的安全区内展示设计稿按钮。
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            // 可用空间变化时重新计算宽高、圆角和字号。
            builder: (_, constraints) => Center(
              child: SizedBox.fromSize(
                size: Size(50.w, 80.h),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  onPressed: () {},
                  child: Text(
                    'OK',
                    style: TextStyle(fontSize: 14.sp),
                    textScaler: TextScaler.noScaling,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
