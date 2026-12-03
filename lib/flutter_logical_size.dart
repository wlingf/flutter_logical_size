import 'package:flutter/widgets.dart';

/// 配置设计稿单位到 Flutter 逻辑像素的换算。
abstract final class LogicalSize {
  /// 当前设计稿配置，在应用构建界面前设置。
  static ({Size size, double pixelRatio})? _design;

  /// 初始化尺寸扩展。
  ///
  /// [designSize] 是设计稿的宽高，单位与传给尺寸扩展的数值一致。
  /// [designPixelRatio] 是每个逻辑像素对应的设计稿像素数。
  /// 普通设计稿使用默认值 1，整套尺寸取自 2× 设计稿时使用 2。
  static void initialize({
    required Size designSize,
    double designPixelRatio = 1,
  }) {
    // 拒绝无效尺寸，保留上一次成功初始化的配置。
    if (!designSize.width.isFinite ||
        !designSize.height.isFinite ||
        designSize.width <= 0 ||
        designSize.height <= 0) {
      throw ArgumentError.value(designSize, 'designSize', '必须是有限的正尺寸');
    }
    if (!designPixelRatio.isFinite || designPixelRatio <= 0) {
      throw ArgumentError.value(
        designPixelRatio,
        'designPixelRatio',
        '必须是有限的正数',
      );
    }

    _design = (size: designSize, pixelRatio: designPixelRatio);
  }

  /// 设计稿基准宽高，以 Flutter 逻辑像素表示。
  static Size get logicalDesignSize {
    // 从同一次初始化同时读取画布和像素倍率。
    final (:size, :pixelRatio) = _configuration;
    return size / pixelRatio;
  }

  /// 将设计稿中的 [value] 换算为 [context] 所在窗口的物理像素。
  ///
  /// 用于需要物理像素的原生绘制或位图 API；Flutter 布局使用逻辑像素。
  static double toPhysicalPixels(num value, BuildContext context) =>
      _toLogicalPixels(value) * MediaQuery.devicePixelRatioOf(context);

  /// 将设计稿中的 [value] 换算为可直接传给 Flutter 的逻辑像素。
  static double _toLogicalPixels(num value) =>
      value / _configuration.pixelRatio;

  /// 读取已配置的画布和像素倍率；遗漏初始化时提示调用入口。
  static ({Size size, double pixelRatio}) get _configuration =>
      _design ?? (throw StateError('请先调用 LogicalSize.initialize()'));
}

/// 将设计稿中的数值换算为 Flutter 逻辑像素。
extension LogicalSizeExtension on num {
  /// 宽度、水平间距或横向偏移。
  double get w => LogicalSize._toLogicalPixels(this);

  /// 高度、垂直间距或纵向偏移。
  double get h => LogicalSize._toLogicalPixels(this);

  /// 字号的逻辑像素值，文本组件可按需应用系统字号缩放。
  double get sp => LogicalSize._toLogicalPixels(this);
}
