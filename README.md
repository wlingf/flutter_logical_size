# flutter_logical_size

Use one set of design dimensions across devices. On iPad, widths, heights, radii, and font sizes grow proportionally with the window’s safe width. Phones, foldables, and Android tablets use fixed Flutter logical pixels.

## Usage

Run `flutter pub add flutter_logical_size`. Initialize the package once before building your app, using the dimensions of your design frame.

```dart
import 'package:flutter/material.dart';
import 'package:flutter_logical_size/flutter_logical_size.dart';

Future<void> main() async {
  await LogicalSize.initialize(designSize: const Size(375, 812));
  runApp(const MaterialApp(home: DemoPage()));
}

class DemoPage extends StatelessWidget {
  const DemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => Center(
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
      ),
    );
  }
}
```

| Extension | Use |
| --- | --- |
| `.w` | Width and horizontal spacing |
| `.h` | Height and vertical spacing |
| `.r` | Radius, icon size, and other uniform layout dimensions |
| `.sp` | Font size |

With a 375-wide design and 750 logical pixels of safe width on iPad, `50.w` and `80.h` produce 100 × 160, `8.r` produces 16, and `14.sp` produces 28. An iPad window narrower than the design uses a scale of 1. Set `scaleOnIPad: false` in `initialize` to use fixed sizes on iPad.

Compute dimensions during layout so they reflect the current window. The example uses `LayoutBuilder` to recalculate when its available space changes. Read the unscaled logical design frame with `LogicalSize.logicalDesignSize`.

The example sets `TextScaler.noScaling` to render the font size calculated by the package. To honor the user's system text size, leave `textScaler` unset.

## Design pixels and device pixels

The default design pixel ratio is 1. If all dimensions come from a 2× design export, pass the frame and dimensions from that export together:

```dart
await LogicalSize.initialize(
  designSize: const Size(750, 1624),
  designPixelRatio: 2,
);

// At a window scale of 1, 100.w == 50.0, 160.h == 80.0, and 28.sp == 14.0.
```

When an API expects physical pixels, call `LogicalSize.toPhysicalPixels(50, context)` with the design value and a context below `MediaQuery`. For a 1× design at window scale 1 and device pixel ratio 3, this returns 150. Exact physical dimensions in millimeters and the appearance of individual glyphs can vary by device.

## Optional page viewport

Wrap a page in `LogicalSizeViewport` inside a bounded layout when its content should grow proportionally on a wider window. With a 375-wide design and a 750-wide window, the page lays out at 375 logical pixels and is displayed at twice that size. Text, spacing, and tap targets all use the same factor. Windows narrower than the design use their available width at 1×.

```dart
LogicalSizeViewport(
  enabled: useFullWidthDesign,
  child: const DemoPage(),
)
```

Use this widget when you need to scale an entire subtree, including ordinary unscaled widget dimensions. To use the viewport’s page-level scaling on iPad, set `scaleOnIPad: false` at initialization. With the default numeric scaling active on iPad, the widget avoids applying a second scale.

## Example

See [example/main.dart](https://github.com/wlingf/flutter_logical_size/blob/main/example/main.dart) for a button and label sized from a 1× design.
