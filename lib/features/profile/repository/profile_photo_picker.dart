import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class ProfilePhotoPicker {
  const ProfilePhotoPicker();

  static const _channel = MethodChannel('zayra/profile_photo');

  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<Uint8List?> pick() => _channel.invokeMethod<Uint8List>('pick');
}
