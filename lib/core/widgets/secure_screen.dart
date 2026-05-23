import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// A wrapper widget that applies FLAG_SECURE to prevent
/// screenshots and screen recordings. Android-only; gracefully
/// skips on other platforms (Windows, iOS, Web).
class SecureScreen extends StatefulWidget {
  final Widget child;
  const SecureScreen({super.key, required this.child});

  @override
  _SecureScreenState createState() => _SecureScreenState();
}

class _SecureScreenState extends State<SecureScreen> {
  @override
  void initState() {
    super.initState();
    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        const MethodChannel('flutter_windowmanager').invokeMethod('addFlags', {'flags': 0x00002000});
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
