import 'package:flutter/material.dart';
import 'package:flutter_logical_size/flutter_logical_size.dart';

/// 配置普通设计稿并启动尺寸演示。
void main() {
  LogicalSize.initialize(designSize: const Size(375, 812));
  runApp(const ExampleApp());
}

/// 展示固定宽高和固定字号如何配合系统安全区。
class ExampleApp extends StatelessWidget {
  /// [key] 控制演示组件的标识。
  const ExampleApp({super.key});

  /// 在 [context] 对应的安全区内展示尺寸固定的按钮。
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: SizedBox.fromSize(
              size: Size(50.w, 80.h),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
    );
  }
}
