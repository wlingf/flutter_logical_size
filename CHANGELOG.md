## 2.0.0

- Scale `.w`, `.h`, `.r`, and `.sp` on iPad using the current safe window width by default.
- Return a future from `LogicalSize.initialize` for apps that want device detection to finish before the first frame.
- Keep fixed logical sizes on phones and Android. Set `scaleOnIPad: false` to use fixed sizes on iPad too.
- Prevent the optional visual viewport from applying a second scale on iPad.

## 1.1.0

- Add `LogicalSizeViewport` to scale a page uniformly to the available width.

## 1.0.0

- Add fixed logical sizing with `.w`, `.h`, and `.sp`.
- Support 1× and higher-density design artwork and conversion to device pixels.
