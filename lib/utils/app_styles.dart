import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Cached text styles and decorations to avoid recreating objects on every build.
/// Google Fonts makes network/cache lookups each time it's called — caching
/// the resulting TextStyle eliminates that overhead on low-end devices.
class AppStyles {
  AppStyles._();

  // ─── Cached Google Fonts base style ───────────────────────────────────
  static final TextStyle _poppinsBase = GoogleFonts.poppins();

  // ─── Text Styles ──────────────────────────────────────────────────────
  static final TextStyle heading28Bold = _poppinsBase.copyWith(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  static final TextStyle heading24Bold = _poppinsBase.copyWith(
    fontSize: 24,
    fontWeight: FontWeight.w600,
  );

  static final TextStyle heading22Bold = _poppinsBase.copyWith(
    fontSize: 22,
    fontWeight: FontWeight.bold,
  );

  static final TextStyle heading20Bold = _poppinsBase.copyWith(
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );

  static final TextStyle heading18Bold = _poppinsBase.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );

  static final TextStyle heading16SemiBold = _poppinsBase.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  static final TextStyle heading16SemiBoldWhite = _poppinsBase.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static final TextStyle body16 = _poppinsBase.copyWith(fontSize: 16);

  static final TextStyle body16Medium = _poppinsBase.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );

  static final TextStyle body14 = _poppinsBase.copyWith(fontSize: 14);

  static final TextStyle body14SemiBold = _poppinsBase.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  static final TextStyle body14White = _poppinsBase.copyWith(
    fontSize: 14,
    color: Colors.white,
  );

  static final TextStyle body13 = _poppinsBase.copyWith(fontSize: 13);

  static final TextStyle body12 = _poppinsBase.copyWith(fontSize: 12);

  static final TextStyle body12Medium = _poppinsBase.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );

  static final TextStyle title42Bold = _poppinsBase.copyWith(
    fontSize: 42,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  static final TextStyle weight36Bold = _poppinsBase.copyWith(
    fontSize: 36,
    fontWeight: FontWeight.w700,
  );

  // Label style used on form fields
  static final TextStyle formLabel = _poppinsBase.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  // ─── Cached Colors ────────────────────────────────────────────────────
  static final Color greenPrimary = Colors.green.shade700;
  static final Color greenDark = Colors.green.shade800;
  static final Color greenLight = Colors.green.shade400;
  static final Color greenBg = Colors.green.shade50;
  static final Color greenBorder = Colors.green.shade300;
  static final Color greenBgLight = Colors.green.shade100;
  static final Color greenBgDark = Colors.green.shade900;
  static final Color greenDisabled = Colors.green.shade300;

  static final Color greyBorder = Colors.grey.shade300;
  static final Color greyBg = Colors.grey.shade50;
  static final Color greyText = Colors.grey.shade600;
  static final Color greyLight = Colors.grey.shade400;
  static final Color greyMedium = Colors.grey.shade500;
  static final Color greyDark = Colors.grey.shade700;
  static final Color greyBgDark = Colors.grey.shade200;

  static final Color orangePrimary = Colors.orange.shade600;
  static final Color orangeDark = Colors.orange.shade700;
  static final Color orangeLight = Colors.orange.shade100;
  static final Color orangeBorder = Colors.orange.shade300;
  static final Color orangeText = Colors.orange.shade800;

  static final Color blueBg = Colors.blue.shade50;
  static final Color blueText = Colors.blue.shade800;
  static final Color blueLight = Colors.blue.shade100;

  static final Color redLight = Colors.red.shade300;
  static final Color redText = Colors.red.shade600;
  static final Color redBg = Colors.red.shade100;
  static final Color redDark = Colors.red.shade800;
  static final Color redButton = Colors.red.shade400;

  static final Color amberBg = Colors.amber.shade50;
  static final Color amberIcon = Colors.amber.shade700;
  static final Color amberText = Colors.amber.shade800;
  static final Color amberSubText = Colors.amber.shade700;

  // ─── Cached Border Objects ────────────────────────────────────────────
  static final BorderRadius radius8 = BorderRadius.circular(8);
  static final BorderRadius radius12 = BorderRadius.circular(12);
  static final BorderRadius radius15 = BorderRadius.circular(15);
  static final BorderRadius radius16 = BorderRadius.circular(16);
  static final BorderRadius radius20 = BorderRadius.circular(20);
  static final BorderRadius radius30 = BorderRadius.circular(30);

  static final BorderSide greyBorderSide = BorderSide(color: greyBorder);
  static final BorderSide greenBorderSide = BorderSide(
    color: greenPrimary,
    width: 2,
  );

  // ─── Cached InputDecoration ───────────────────────────────────────────
  static InputDecoration inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: greyLight),
      border: OutlineInputBorder(
        borderRadius: radius12,
        borderSide: greyBorderSide,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius12,
        borderSide: greyBorderSide,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius12,
        borderSide: greenBorderSide,
      ),
      filled: true,
      fillColor: greyBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  // ─── Cached Gradients ─────────────────────────────────────────────────
  static final LinearGradient greenGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [greenPrimary, greenLight],
  );

  // ─── Cached Box Shadows ───────────────────────────────────────────────
  static final List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.1),
      blurRadius: 20,
      offset: const Offset(0, 10),
    ),
  ];

  static final List<BoxShadow> iconShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.2),
      blurRadius: 10,
      offset: const Offset(0, 5),
    ),
  ];

  // ─── Preload Google Fonts ─────────────────────────────────────────────
  /// Call this once at app startup to preload the font and avoid
  /// any first-frame delay on low-end devices.
  static Future<void> preload() async {
    await GoogleFonts.pendingFonts([_poppinsBase]);
  }
}
