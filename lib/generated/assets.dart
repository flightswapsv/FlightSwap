import 'package:flutter/widgets.dart';

class Assets {
  Assets._();

  static const AssetGenImage logo = AssetGenImage('assets/images/logo.png');
  static const $AssetsAssetsGen assets = $AssetsAssetsGen();
}

class $AssetsAssetsGen {
  const $AssetsAssetsGen();

  final $AssetsImagesGen images = const $AssetsImagesGen();
}

class $AssetsImagesGen {
  const $AssetsImagesGen();

  final $AssetsSplashGen splash = const $AssetsSplashGen();
}

class $AssetsSplashGen {
  const $AssetsSplashGen();

  final String a1Mp4 = 'assets/images/splash/1.mp4';
  final AssetGenImage a1Jpeg = const AssetGenImage(
    'assets/images/splash/1.jpeg',
  );
  final String a10Mp4 = 'assets/images/splash/10.mp4';
  final AssetGenImage a10Jpeg = const AssetGenImage(
    'assets/images/splash/10.jpeg',
  );
  final String a11Mp4 = 'assets/images/splash/11.mp4';
  final AssetGenImage a11Jpeg = const AssetGenImage(
    'assets/images/splash/11.jpeg',
  );
  final String a12Mp4 = 'assets/images/splash/12.mp4';
  final AssetGenImage a12Jpeg = const AssetGenImage(
    'assets/images/splash/12.jpeg',
  );
  final String a13Mp4 = 'assets/images/splash/13.mp4';
  final AssetGenImage a13Jpeg = const AssetGenImage(
    'assets/images/splash/13.jpeg',
  );
  final String a14Mp4 = 'assets/images/splash/14.mp4';
  final AssetGenImage a14Jpeg = const AssetGenImage(
    'assets/images/splash/14.jpeg',
  );
  final String a15Mp4 = 'assets/images/splash/15.mp4';
  final AssetGenImage a15Jpeg = const AssetGenImage(
    'assets/images/splash/15.jpeg',
  );
  final String a16Mp4 = 'assets/images/splash/16.mp4';
  final AssetGenImage a16Jpeg = const AssetGenImage(
    'assets/images/splash/16.jpeg',
  );
  final String a17Mp4 = 'assets/images/splash/17.mp4';
  final AssetGenImage a17Jpeg = const AssetGenImage(
    'assets/images/splash/17.jpeg',
  );
  final AssetGenImage a18 = const AssetGenImage('assets/images/splash/18.jpeg');
  final AssetGenImage a19 = const AssetGenImage('assets/images/splash/19.jpeg');
  final String a2Mp4 = 'assets/images/splash/2.mp4';
  final AssetGenImage a2Jpeg = const AssetGenImage(
    'assets/images/splash/2.jpeg',
  );
  final AssetGenImage a20 = const AssetGenImage('assets/images/splash/20.jpeg');
  final AssetGenImage a21 = const AssetGenImage('assets/images/splash/21.jpeg');
  final AssetGenImage a22 = const AssetGenImage('assets/images/splash/22.jpeg');
  final AssetGenImage a23 = const AssetGenImage('assets/images/splash/23.jpeg');
  final AssetGenImage a24 = const AssetGenImage('assets/images/splash/24.jpeg');
  final AssetGenImage a25 = const AssetGenImage('assets/images/splash/25.jpeg');
  final AssetGenImage a26 = const AssetGenImage('assets/images/splash/26.jpeg');
  final AssetGenImage a27 = const AssetGenImage('assets/images/splash/27.jpeg');
  final AssetGenImage a28 = const AssetGenImage('assets/images/splash/28.jpeg');
  final AssetGenImage a29 = const AssetGenImage('assets/images/splash/29.jpeg');
  final String a3Mp4 = 'assets/images/splash/3.mp4';
  final AssetGenImage a3Jpeg = const AssetGenImage(
    'assets/images/splash/3.jpeg',
  );
  final AssetGenImage a30 = const AssetGenImage('assets/images/splash/30.jpeg');
  final String a4Mp4 = 'assets/images/splash/4.mp4';
  final AssetGenImage a4Jpeg = const AssetGenImage(
    'assets/images/splash/4.jpeg',
  );
  final String a5Mp4 = 'assets/images/splash/5.mp4';
  final AssetGenImage a5Jpeg = const AssetGenImage(
    'assets/images/splash/5.jpeg',
  );
  final String a6Mp4 = 'assets/images/splash/6.mp4';
  final AssetGenImage a6Jpeg = const AssetGenImage(
    'assets/images/splash/6.jpeg',
  );
  final String a7Mp4 = 'assets/images/splash/7.mp4';
  final AssetGenImage a7Jpeg = const AssetGenImage(
    'assets/images/splash/7.jpeg',
  );
  final String a8Mp4 = 'assets/images/splash/8.mp4';
  final AssetGenImage a8Jpeg = const AssetGenImage(
    'assets/images/splash/8.jpeg',
  );
  final String a9Mp4 = 'assets/images/splash/9.mp4';
  final AssetGenImage a9Jpeg = const AssetGenImage(
    'assets/images/splash/9.jpeg',
  );
}

class AssetGenImage {
  const AssetGenImage(this._assetName, {this.size, this.flavors = const {}});

  final String _assetName;

  final Size? size;
  final Set<String> flavors;

  Image image({
    Key? key,
    AssetBundle? bundle,
    ImageFrameBuilder? frameBuilder,
    ImageErrorWidgetBuilder? errorBuilder,
    String? semanticLabel,
    bool excludeFromSemantics = false,
    double? scale,
    double? width,
    double? height,
    Color? color,
    Animation<double>? opacity,
    BlendMode? colorBlendMode,
    BoxFit? fit,
    AlignmentGeometry alignment = Alignment.center,
    ImageRepeat repeat = ImageRepeat.noRepeat,
    Rect? centerSlice,
    bool matchTextDirection = false,
    bool gaplessPlayback = false,
    bool isAntiAlias = false,
    String? package,
    FilterQuality filterQuality = FilterQuality.low,
    int? cacheWidth,
    int? cacheHeight,
  }) {
    return Image.asset(
      _assetName,
      key: key,
      bundle: bundle,
      frameBuilder: frameBuilder,
      errorBuilder: errorBuilder,
      semanticLabel: semanticLabel,
      excludeFromSemantics: excludeFromSemantics,
      scale: scale,
      width: width,
      height: height,
      color: color,
      opacity: opacity,
      colorBlendMode: colorBlendMode,
      fit: fit,
      alignment: alignment,
      repeat: repeat,
      centerSlice: centerSlice,
      matchTextDirection: matchTextDirection,
      gaplessPlayback: gaplessPlayback,
      isAntiAlias: isAntiAlias,
      package: package,
      filterQuality: filterQuality,
      cacheWidth: cacheWidth,
      cacheHeight: cacheHeight,
    );
  }

  ImageProvider provider({AssetBundle? bundle, String? package}) {
    return AssetImage(_assetName, bundle: bundle, package: package);
  }

  Widget custom({
    Key? key,
    required Widget Function(BuildContext context, String assetPath) builder,
  }) {
    return Builder(
      key: key,
      builder: (context) => builder(context, _assetName),
    );
  }

  String get path => _assetName;

  String get keyName => _assetName;
}

class SvgGenImage {
  const SvgGenImage(this._assetName);

  final String _assetName;

  Widget custom({
    Key? key,
    required Widget Function(BuildContext context, String assetPath) builder,
  }) {
    return Builder(
      key: key,
      builder: (context) => builder(context, _assetName),
    );
  }

  String get path => _assetName;

  String get keyName => _assetName;
}

class LottieGenImage {
  const LottieGenImage(this._assetName);

  final String _assetName;

  Widget custom({
    Key? key,
    required Widget Function(BuildContext context, String assetPath) builder,
  }) {
    return Builder(
      key: key,
      builder: (context) => builder(context, _assetName),
    );
  }

  String get path => _assetName;

  String get keyName => _assetName;
}
