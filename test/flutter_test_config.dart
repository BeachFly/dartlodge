import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dart_lodge/core/utils/app_text_styles.dart';

/// Auto-discovered by `flutter test`. Disables continuous animations
/// (e.g. `PulsingNextButtonWidget`) so `pumpAndSettle` doesn't hang on
/// indefinite repeats, and loads the app's bundled font variants before test
/// widgets mount so font-change notifications cannot schedule frames at teardown.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  final binding = TestWidgetsFlutterBinding.instance;
  binding.platformDispatcher.accessibilityFeaturesTestValue =
      const _DisableAnimations();
  await GoogleFonts.pendingFonts([
    AppTextStyles.displayLarge,
    AppTextStyles.headlineSmall,
    AppTextStyles.headlineLarge,
    AppTextStyles.bodyLarge,
    AppTextStyles.multiplierLabel,
    AppTextStyles.titleMedium,
  ]);
  await testMain();
}

class _DisableAnimations implements AccessibilityFeatures {
  const _DisableAnimations();
  @override
  bool get accessibleNavigation => false;
  @override
  bool get boldText => false;
  @override
  bool get disableAnimations => true;
  @override
  bool get highContrast => false;
  @override
  bool get invertColors => false;
  @override
  bool get onOffSwitchLabels => false;
  @override
  bool get reduceMotion => false;
  @override
  bool get supportsAnnounce => false;
  // Added in Flutter 3.44 — mirror the real "no accessibility flags" defaults
  // (animated images/videos auto-play; cursor non-deterministic). Only
  // disableAnimations deviates, which is this fake's whole purpose.
  @override
  bool get autoPlayAnimatedImages => true;
  @override
  bool get autoPlayVideos => true;
  @override
  bool get deterministicCursor => false;
}
