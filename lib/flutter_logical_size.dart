import 'dart:ui' show DisplayFeature;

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

/// 将设计稿布局按可用宽度等比放大，适用于需要铺满宽窗的页面。
///
/// 应放在具有有限宽高的区域中。子树按设计稿逻辑宽度布局，并随
/// 父约束变化更新画面与触摸坐标。窗口窄于设计稿时使用原有约束。
class LogicalSizeViewport extends StatelessWidget {
  /// [child] 为要等比放大的页面。[enabled] 控制是否启用。
  const LogicalSizeViewport(
      {super.key, required this.child, this.enabled = true});

  /// 缩放作用域内的页面。
  final Widget child;

  /// 设置为 false 时使用父级提供的原始尺寸。
  final bool enabled;

  /// 根据 [context] 所在位置的父约束计算子树实际使用的设计坐标。
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 滚动方向无界时沿用子组件自己的尺寸，避免传入无穷约束。
        final availableSize = constraints.biggest;
        if (!availableSize.isFinite || availableSize.isEmpty) return child;

        // 较窄窗口沿用原尺寸，较宽窗口按设计稿宽度计算统一倍率。
        final designWidth =
            enabled ? LogicalSize.logicalDesignSize.width : availableSize.width;
        final scale = availableSize.width > designWidth
            ? availableSize.width / designWidth
            : 1.0;
        final media = MediaQuery.maybeOf(context);
        final content = media == null
            ? child
            : MediaQuery(
                data: scale == 1 ? media : _scaledMediaQuery(media, scale),
                child: child,
              );

        // 先确定内容布局尺寸，再以相同比例转换绘制、命中和可访问性坐标。
        return SizedBox.fromSize(
          size: availableSize,
          child: FittedBox(
            alignment: Alignment.topLeft,
            child:
                SizedBox.fromSize(size: availableSize / scale, child: content),
          ),
        );
      },
    );
  }

  /// 把窗口 [source] 按 [scale] 换算到子树坐标，保留实际安全边距和图片清晰度。
  static MediaQueryData _scaledMediaQuery(MediaQueryData source, double scale) {
    return source.copyWith(
      size: source.size / scale,
      devicePixelRatio: source.devicePixelRatio * scale,
      padding: source.padding / scale,
      viewPadding: source.viewPadding / scale,
      viewInsets: source.viewInsets / scale,
      systemGestureInsets: source.systemGestureInsets / scale,
      displayFeatures: [
        for (final feature in source.displayFeatures)
          DisplayFeature(
            bounds: Rect.fromLTRB(
              feature.bounds.left / scale,
              feature.bounds.top / scale,
              feature.bounds.right / scale,
              feature.bounds.bottom / scale,
            ),
            type: feature.type,
            state: feature.state,
          ),
      ],
    );
  }
}