# flutter_logical_size

Keep design dimensions consistent across Android and iOS phones, tablets, and foldables. With a 1× design, `50.w`, `80.h`, and `14.sp` give 50, 80, and 14 Flutter logical pixels on every window. Flutter uses the device pixel ratio when drawing them on screen.

## Usage

Run `flutter pub add flutter_logical_size`. Initialize the package once before building your app, using the dimensions of your design frame.

```dart
import 'package:flutter/material.dart';
import 'package:flutter_logical_size/flutter_logical_size.dart';

void main() {
  LogicalSize.initialize(designSize: const Size(375, 812));
  runApp(const MaterialApp(home: DemoPage()));
}

class DemoPage extends StatelessWidget {
  const DemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SizedBox.fromSize(
            size: Size(50.w, 80.h),
            child: Center(
              child: Text(
                'OK',
                style: TextStyle(fontSize: 14.sp),
                textScaler: TextScaler.noScaling,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

| Extension | Use |
| --- | --- |
| `.w` | Width and horizontal spacing |
| `.h` | Height and vertical spacing |
| `.sp` | Font size |

All three extensions use the same design pixel ratio. The design frame is recorded as a reference and can be read in logical pixels with `LogicalSize.logicalDesignSize`. Use `LayoutBuilder` or other parent constraints for responsive layouts. The parent still controls how much space a widget can use when the window is narrow.

The example sets `TextScaler.noScaling` to render a fixed 14 logical-pixel font size. To honor the user's system text size, leave `textScaler` unset.

## Design pixels and device pixels

The default design pixel ratio is 1. If all dimensions come from a 2× design export, pass the frame and dimensions from that export together:

```dart
LogicalSize.initialize(
  designSize: const Size(750, 1624),
  designPixelRatio: 2,
);

// 100.w == 50.0, 160.h == 80.0, 28.sp == 14.0
```

When an API expects physical pixels, call `LogicalSize.toPhysicalPixels(50, context)` with the design value and a context below `MediaQuery`. For a 1× design on a window with a device pixel ratio of 3, this returns 150. Exact physical dimensions in millimeters and the appearance of individual glyphs can vary by device.

## Scale a page to its available width

Wrap a page in `LogicalSizeViewport` inside a bounded layout when its content should grow proportionally on a wider window. With a 375-wide design and a 750-wide window, the page lays out at 375 logical pixels and is displayed at twice that size. Text, spacing, and tap targets all use the same factor. Windows narrower than the design use their available width at 1×.

```dart
LogicalSizeViewport(
  enabled: useFullWidthDesign,
  child: const DemoPage(),
)
```

Set `enabled` according to the page or window where you want this behavior. The width, height, and font-size extensions continue to return design logical pixels. The viewport applies the display scale to the wrapped subtree.

## Example

See [example/main.dart](https://github.com/wlingf/flutter_logical_size/blob/main/example/main.dart) for a 50 × 80 button and fixed 14 logical-pixel text. The package has no native code or third-party runtime dependencies.
