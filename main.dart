import 'dart:convert';
import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

import 'browser_runtime_stub.dart'
    if (dart.library.html) 'browser_runtime_web.dart';
import 'firebase_options.dart';

const _cloudinaryCloudName = 'dmdzxgu6g';
const _cloudinaryUploadPreset = 'ml_default';

// ═══════════════════════════════════════════════════════════
// DESIGN TOKENS
// ═══════════════════════════════════════════════════════════

class D {
  static const bg = Color(0xFF0D1117);
  static const surface = Color(0xFF161B27);
  static const card = Color(0xFF1C2333);
  static const cardAlt = Color(0xFF212840);
  static const border = Color(0xFF2A3350);

  static const yellow = Color(0xFFF5E642);
  static const yellowDk = Color(0xFFD4C800);

  static const green = Color(0xFF22C55E);
  static const red = Color(0xFFEF4444);
  static const blue = Color(0xFF3B82F6);
  static const purple = Color(0xFF8B5CF6);
  static const orange = Color(0xFFF97316);
  static const teal = Color(0xFF14B8A6);
  static const pink = Color(0xFFEC4899);

  static const textPri = Color(0xFFF1F5F9);
  static const textSec = Color(0xFF94A3B8);
  static const textMut = Color(0xFF475569);
}

// Light theme colors (context-aware helpers)
class DL {
  static const bg = Color(0xFFF5F7FA);
  static const surface = Color(0xFFFFFFFF);
  static const card = Color(0xFFFFFFFF);
  static const border = Color(0xFFE2E8F0);
  static const textPri = Color(0xFF1A202C);
  static const textSec = Color(0xFF718096);
  static const textMut = Color(0xFFCBD5E0);
}

class AppPalette {
  final bool isLight;
  const AppPalette(this.isLight);

  Color get bg => isLight ? const Color(0xFFF7F3E8) : D.bg;
  Color get surface => isLight ? const Color(0xFFFFFDF8) : D.surface;
  Color get card => isLight ? const Color(0xFFFFFFFF) : D.card;
  Color get cardAlt => isLight ? const Color(0xFFFFF7D4) : D.cardAlt;
  Color get input => isLight ? const Color(0xFFFFFCF2) : D.bg;
  Color get border => isLight ? const Color(0xFFE7DFC5) : D.border;
  Color get textPri => isLight ? const Color(0xFF17212B) : D.textPri;
  Color get textSec => isLight ? const Color(0xFF60707A) : D.textSec;
  Color get textMut => isLight ? const Color(0xFF9EACB5) : D.textMut;
  Color get nav => isLight ? const Color(0xFFFFF9E8) : D.surface;
  Color get dialog => isLight ? const Color(0xFFFFFBF4) : D.card;
  Color get yellow => D.yellow;
  Color get yellowDark => D.yellowDk;
  Color get glow => isLight ? const Color(0xFFEBCF62) : D.yellow.withAlpha(80);
}

extension AppPaletteContext on BuildContext {
  AppPalette get app =>
      AppPalette(Theme.of(this).brightness == Brightness.light);
  bool get isLightApp => Theme.of(this).brightness == Brightness.light;
}

// ═══════════════════════════════════════════════════════════
// GRAPHIC ICON WIDGETS (replaces basic emojis)
// ═══════════════════════════════════════════════════════════

class AppIcon extends StatelessWidget {
  final String type;
  final double size;
  const AppIcon(this.type, {super.key, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _IconPainter(type, size)));
  }
}

class _IconPainter extends CustomPainter {
  final String type;
  final double size;
  const _IconPainter(this.type, this.size);

  @override
  void paint(Canvas canvas, Size s) {
    final cx = s.width / 2;
    final cy = s.height / 2;
    final r = math.min(cx, cy) * 0.85;

    switch (type) {
      case 'salary':
        _drawMoneyBag(canvas, cx, cy, r, const Color(0xFF22C55E));
        break;
      case 'freelance':
        _drawLaptop(canvas, cx, cy, r, const Color(0xFF3B82F6));
        break;
      case 'gift':
        _drawGift(canvas, cx, cy, r, const Color(0xFFEC4899));
        break;
      case 'investment':
        _drawChart(canvas, cx, cy, r, const Color(0xFFF5E642));
        break;
      case 'food':
        _drawFork(canvas, cx, cy, r, const Color(0xFFEF4444));
        break;
      case 'transport':
        _drawCar(canvas, cx, cy, r, const Color(0xFF14B8A6));
        break;
      case 'shopping':
        _drawBag(canvas, cx, cy, r, const Color(0xFFF97316));
        break;
      case 'health':
        _drawHeart(canvas, cx, cy, r, const Color(0xFF22C55E));
        break;
      case 'entertainment':
        _drawStar(canvas, cx, cy, r, const Color(0xFF8B5CF6));
        break;
      case 'housing':
        _drawHouse(canvas, cx, cy, r, const Color(0xFF3B82F6));
        break;
      case 'education':
        _drawBook(canvas, cx, cy, r, const Color(0xFFF59E0B));
        break;
      case 'subscriptions':
        _drawPlay(canvas, cx, cy, r, const Color(0xFFEC4899));
        break;
      case 'electronics':
        _drawLaptop(canvas, cx, cy, r, const Color(0xFF3B82F6));
        break;
      case 'vehicle':
        _drawCar(canvas, cx, cy, r, const Color(0xFF14B8A6));
        break;
      case 'travel':
        _drawPlane(canvas, cx, cy, r, const Color(0xFF8B5CF6));
        break;
      case 'home':
        _drawHouse(canvas, cx, cy, r, const Color(0xFF3B82F6));
        break;
      case 'goal_other':
        _drawStar(canvas, cx, cy, r, const Color(0xFFF5E642));
        break;
      case 'deposit':
        _drawArrowDown(canvas, cx, cy, r, const Color(0xFFF5E642));
        break;
      case 'logo':
        _drawLogo(canvas, cx, cy, r);
        break;
      default:
        _drawDollar(canvas, cx, cy, r, const Color(0xFF22C55E));
    }
  }

  void _drawMoneyBag(Canvas c, double cx, double cy, double r, Color color) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path();
    path.addOval(Rect.fromCenter(
        center: Offset(cx, cy + r * 0.1), width: r * 1.5, height: r * 1.4));
    c.drawPath(path, p);
    final neck = Paint()
      ..color = color.withAlpha(200)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.3
      ..strokeCap = StrokeCap.round;
    c.drawLine(Offset(cx, cy - r * 0.2), Offset(cx, cy - r * 0.55), neck);
    final knot = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    c.drawCircle(Offset(cx, cy - r * 0.62), r * 0.18, knot);
    final dollar = Paint()
      ..color = Colors.black.withAlpha(120)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.1
      ..strokeCap = StrokeCap.round;
    c.drawLine(Offset(cx, cy - r * 0.1), Offset(cx, cy + r * 0.4), dollar);
  }

  void _drawLaptop(Canvas c, double cx, double cy, double r, Color color) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final screen = RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(cx, cy - r * 0.1), width: r * 1.6, height: r * 1.1),
        const Radius.circular(4));
    c.drawRRect(screen, p);
    final innerP = Paint()
      ..color = Colors.black.withAlpha(100)
      ..style = PaintingStyle.fill;
    final inner = RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(cx, cy - r * 0.1), width: r * 1.3, height: r * 0.8),
        const Radius.circular(2));
    c.drawRRect(inner, innerP);
    final base = RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(cx, cy + r * 0.55),
            width: r * 1.8,
            height: r * 0.22),
        const Radius.circular(3));
    c.drawRRect(base, p);
  }

  void _drawGift(Canvas c, double cx, double cy, double r, Color color) {
    final bodyRect = Rect.fromCenter(
        center: Offset(cx, cy + r * 0.22), width: r * 1.54, height: r * 1.02);
    final lidRect = Rect.fromCenter(
        center: Offset(cx, cy - r * 0.3), width: r * 1.64, height: r * 0.38);
    final body = Paint()
      ..shader = LinearGradient(
        colors: [color.withAlpha(235), const Color(0xFFD946EF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bodyRect);
    final lid = Paint()
      ..shader = LinearGradient(
        colors: [const Color(0xFFFB7185), color],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(lidRect);
    final ribbon = Paint()
      ..color = const Color(0xFFF8FAFC)
      ..style = PaintingStyle.fill;
    final shine = Paint()
      ..color = Colors.white.withAlpha(70)
      ..style = PaintingStyle.fill;

    c.drawRRect(
        RRect.fromRectAndRadius(bodyRect, Radius.circular(r * 0.24)), body);
    c.drawRRect(
        RRect.fromRectAndRadius(lidRect, Radius.circular(r * 0.18)), lid);
    c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(cx - r * 0.24, cy + r * 0.04),
                width: r * 0.42,
                height: r * 1.2),
            Radius.circular(r * 0.12)),
        shine);
    c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(cx, cy + r * 0.08),
                width: r * 0.2,
                height: r * 1.42),
            Radius.circular(r * 0.12)),
        ribbon);
    c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(cx, cy - r * 0.3),
                width: r * 1.64,
                height: r * 0.18),
            Radius.circular(r * 0.12)),
        ribbon);

    final bowFill = Paint()
      ..color = const Color(0xFFF8FAFC)
      ..style = PaintingStyle.fill;
    final leftBow = Path()
      ..moveTo(cx - r * 0.1, cy - r * 0.52)
      ..quadraticBezierTo(
          cx - r * 0.72, cy - r * 0.94, cx - r * 0.38, cy - r * 0.25)
      ..quadraticBezierTo(
          cx - r * 0.12, cy - r * 0.15, cx - r * 0.02, cy - r * 0.45)
      ..close();
    final rightBow = Path()
      ..moveTo(cx + r * 0.1, cy - r * 0.52)
      ..quadraticBezierTo(
          cx + r * 0.72, cy - r * 0.94, cx + r * 0.38, cy - r * 0.25)
      ..quadraticBezierTo(
          cx + r * 0.12, cy - r * 0.15, cx + r * 0.02, cy - r * 0.45)
      ..close();
    c.drawPath(leftBow, bowFill);
    c.drawPath(rightBow, bowFill);
    c.drawCircle(Offset(cx, cy - r * 0.42), r * 0.12,
        Paint()..color = color.withAlpha(220));
  }

  void _drawChart(Canvas c, double cx, double cy, double r, Color color) {
    final bg = Paint()
      ..color = color.withAlpha(30)
      ..style = PaintingStyle.fill;
    c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(cx, cy), width: r * 2, height: r * 2),
            const Radius.circular(6)),
        bg);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.18
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    path.moveTo(cx - r * 0.7, cy + r * 0.4);
    path.lineTo(cx - r * 0.3, cy + r * 0.1);
    path.lineTo(cx + r * 0.1, cy + r * 0.3);
    path.lineTo(cx + r * 0.6, cy - r * 0.4);
    c.drawPath(path, p);
    c.drawCircle(
        Offset(cx + r * 0.6, cy - r * 0.4),
        r * 0.12,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill);
  }

  void _drawFork(Canvas c, double cx, double cy, double r, Color color) {
    final plateFill = Paint()
      ..color = color.withAlpha(32)
      ..style = PaintingStyle.fill;
    final plateStroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.15;
    final utensil = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.14
      ..strokeCap = StrokeCap.round;

    c.drawCircle(Offset(cx, cy), r * 0.6, plateFill);
    c.drawCircle(Offset(cx, cy), r * 0.6, plateStroke);
    c.drawCircle(Offset(cx, cy), r * 0.28, plateStroke);

    final forkX = cx - r * 0.86;
    c.drawLine(
        Offset(forkX, cy - r * 0.54), Offset(forkX, cy + r * 0.52), utensil);
    for (final dx in [-0.16, 0.0, 0.16]) {
      c.drawLine(Offset(forkX + r * dx, cy - r * 0.56),
          Offset(forkX + r * dx, cy - r * 0.24), utensil);
    }

    final knife = Path()
      ..moveTo(cx + r * 0.72, cy - r * 0.55)
      ..quadraticBezierTo(
          cx + r * 1.0, cy - r * 0.26, cx + r * 0.86, cy + r * 0.2)
      ..lineTo(cx + r * 0.7, cy + r * 0.52)
      ..lineTo(cx + r * 0.56, cy + r * 0.5)
      ..lineTo(cx + r * 0.62, cy - r * 0.55)
      ..close();
    c.drawPath(
        knife,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill);
    c.drawLine(
        Offset(cx + r * 0.66, cy - r * 0.18),
        Offset(cx + r * 0.8, cy + r * 0.08),
        Paint()
          ..color = Colors.white.withAlpha(90)
          ..strokeWidth = r * 0.08
          ..strokeCap = StrokeCap.round);
  }

  void _drawCar(Canvas c, double cx, double cy, double r, Color color) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final body = Path();
    body.moveTo(cx - r * 0.8, cy + r * 0.2);
    body.lineTo(cx - r * 0.6, cy - r * 0.2);
    body.lineTo(cx - r * 0.2, cy - r * 0.6);
    body.lineTo(cx + r * 0.2, cy - r * 0.6);
    body.lineTo(cx + r * 0.6, cy - r * 0.2);
    body.lineTo(cx + r * 0.8, cy + r * 0.2);
    body.close();
    c.drawPath(body, p);
    final wheel = Paint()
      ..color = Colors.black.withAlpha(150)
      ..style = PaintingStyle.fill;
    c.drawCircle(Offset(cx - r * 0.45, cy + r * 0.35), r * 0.22, wheel);
    c.drawCircle(Offset(cx + r * 0.45, cy + r * 0.35), r * 0.22, wheel);
    final glass = Paint()
      ..color = Colors.white.withAlpha(120)
      ..style = PaintingStyle.fill;
    c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(cx, cy - r * 0.35),
                width: r * 0.6,
                height: r * 0.3),
            const Radius.circular(3)),
        glass);
  }

  void _drawBag(Canvas c, double cx, double cy, double r, Color color) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(cx, cy + r * 0.1),
                width: r * 1.5,
                height: r * 1.4),
            const Radius.circular(6)),
        p);
    final handle = Paint()
      ..color = color.withAlpha(200)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.22
      ..strokeCap = StrokeCap.round;
    c.drawArc(
        Rect.fromCenter(
            center: Offset(cx, cy - r * 0.55), width: r * 0.8, height: r * 0.7),
        math.pi,
        math.pi,
        false,
        handle);
  }

  void _drawHeart(Canvas c, double cx, double cy, double r, Color color) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path();
    path.moveTo(cx, cy + r * 0.5);
    path.cubicTo(cx - r * 1.0, cy + r * 0.1, cx - r * 1.0, cy - r * 0.6, cx,
        cy - r * 0.1);
    path.cubicTo(cx + r * 1.0, cy - r * 0.6, cx + r * 1.0, cy + r * 0.1, cx,
        cy + r * 0.5);
    c.drawPath(path, p);
    final cross = Paint()
      ..color = Colors.white.withAlpha(200)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.22
      ..strokeCap = StrokeCap.round;
    c.drawLine(Offset(cx, cy - r * 0.2), Offset(cx, cy + r * 0.3), cross);
    c.drawLine(Offset(cx - r * 0.25, cy + r * 0.05),
        Offset(cx + r * 0.25, cy + r * 0.05), cross);
  }

  void _drawStar(Canvas c, double cx, double cy, double r, Color color) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path();
    for (int i = 0; i < 5; i++) {
      final outer = i * 2 * math.pi / 5 - math.pi / 2;
      final inner = outer + math.pi / 5;
      if (i == 0)
        path.moveTo(
            cx + r * 0.9 * math.cos(outer), cy + r * 0.9 * math.sin(outer));
      else
        path.lineTo(
            cx + r * 0.9 * math.cos(outer), cy + r * 0.9 * math.sin(outer));
      path.lineTo(
          cx + r * 0.4 * math.cos(inner), cy + r * 0.4 * math.sin(inner));
    }
    path.close();
    c.drawPath(path, p);
  }

  void _drawHouse(Canvas c, double cx, double cy, double r, Color color) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final body = RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(cx, cy + r * 0.25),
            width: r * 1.4,
            height: r * 0.95),
        const Radius.circular(3));
    c.drawRRect(body, p);
    final roofPath = Path();
    roofPath.moveTo(cx - r * 0.85, cy - r * 0.15);
    roofPath.lineTo(cx, cy - r * 0.85);
    roofPath.lineTo(cx + r * 0.85, cy - r * 0.15);
    roofPath.close();
    c.drawPath(roofPath, p);
    final door = Paint()
      ..color = Colors.black.withAlpha(100)
      ..style = PaintingStyle.fill;
    c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(cx, cy + r * 0.5),
                width: r * 0.35,
                height: r * 0.55),
            const Radius.circular(2)),
        door);
  }

  void _drawBook(Canvas c, double cx, double cy, double r, Color color) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(cx, cy), width: r * 1.5, height: r * 1.6),
            const Radius.circular(4)),
        p);
    final spine = Paint()
      ..color = color.withAlpha(180)
      ..style = PaintingStyle.fill;
    c.drawRect(
        Rect.fromCenter(
            center: Offset(cx - r * 0.55, cy),
            width: r * 0.25,
            height: r * 1.6),
        spine);
    final line = Paint()
      ..color = Colors.white.withAlpha(100)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.1
      ..strokeCap = StrokeCap.round;
    c.drawLine(Offset(cx - r * 0.1, cy - r * 0.3),
        Offset(cx + r * 0.5, cy - r * 0.3), line);
    c.drawLine(Offset(cx - r * 0.1, cy), Offset(cx + r * 0.5, cy), line);
    c.drawLine(Offset(cx - r * 0.1, cy + r * 0.3),
        Offset(cx + r * 0.5, cy + r * 0.3), line);
  }

  void _drawPlay(Canvas c, double cx, double cy, double r, Color color) {
    final bg = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    c.drawCircle(Offset(cx, cy), r, bg);
    final arrow = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final path = Path();
    path.moveTo(cx - r * 0.2, cy - r * 0.45);
    path.lineTo(cx + r * 0.5, cy);
    path.lineTo(cx - r * 0.2, cy + r * 0.45);
    path.close();
    c.drawPath(path, arrow);
  }

  void _drawPlane(Canvas c, double cx, double cy, double r, Color color) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final body = Path();
    body.moveTo(cx - r * 0.8, cy + r * 0.2);
    body.lineTo(cx + r * 0.9, cy);
    body.lineTo(cx - r * 0.8, cy - r * 0.2);
    body.lineTo(cx - r * 0.5, cy);
    body.close();
    c.drawPath(body, p);
    final wing = Path();
    wing.moveTo(cx - r * 0.2, cy);
    wing.lineTo(cx + r * 0.2, cy - r * 0.6);
    wing.lineTo(cx + r * 0.3, cy - r * 0.5);
    wing.lineTo(cx + r * 0.0, cy + r * 0.05);
    wing.close();
    c.drawPath(wing, p);
    final tail = Path();
    tail.moveTo(cx - r * 0.55, cy - r * 0.05);
    tail.lineTo(cx - r * 0.2, cy - r * 0.45);
    tail.lineTo(cx - r * 0.15, cy - r * 0.35);
    tail.lineTo(cx - r * 0.45, cy);
    tail.close();
    c.drawPath(tail, p);
  }

  void _drawArrowDown(Canvas c, double cx, double cy, double r, Color color) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.25
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    c.drawLine(Offset(cx, cy - r * 0.6), Offset(cx, cy + r * 0.4), p);
    final arrowP = Path();
    arrowP.moveTo(cx - r * 0.45, cy + r * 0.1);
    arrowP.lineTo(cx, cy + r * 0.6);
    arrowP.lineTo(cx + r * 0.45, cy + r * 0.1);
    c.drawPath(arrowP, p);
  }

  void _drawDollar(Canvas c, double cx, double cy, double r, Color color) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.18
      ..strokeCap = StrokeCap.round;
    c.drawArc(
        Rect.fromCenter(
            center: Offset(cx, cy - r * 0.15), width: r * 1.2, height: r * 0.9),
        -0.4,
        math.pi + 0.8,
        false,
        p);
    c.drawArc(
        Rect.fromCenter(
            center: Offset(cx, cy + r * 0.25), width: r * 1.2, height: r * 0.9),
        math.pi - 0.4,
        math.pi + 0.8,
        false,
        p);
    c.drawLine(Offset(cx, cy - r * 0.75), Offset(cx, cy + r * 0.75), p);
  }

  void _drawLogo(Canvas c, double cx, double cy, double r) {
    final shellRect = Rect.fromCenter(
        center: Offset(cx, cy), width: r * 2.18, height: r * 2.18);
    final shell = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF0B1220), Color(0xFF1B2436)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(shellRect);
    final shellStroke = Paint()
      ..color = const Color(0xFF334155)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.08;
    final coinRect = Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.74);
    final coin = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFF7B2), Color(0xFFF5E642), Color(0xFFD8B317)],
        stops: [0.0, 0.62, 1.0],
      ).createShader(coinRect);

    c.drawRRect(
        RRect.fromRectAndRadius(shellRect, Radius.circular(r * 0.6)), shell);
    c.drawRRect(RRect.fromRectAndRadius(shellRect, Radius.circular(r * 0.6)),
        shellStroke);

    c.drawCircle(Offset(cx, cy), r * 0.74, coin);
    c.drawCircle(
        Offset(cx, cy),
        r * 0.74,
        Paint()
          ..color = const Color(0xFFB8870A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.08);
    c.drawCircle(Offset(cx - r * 0.18, cy - r * 0.2), r * 0.16,
        Paint()..color = Colors.white.withAlpha(110));

    final symbol = Paint()
      ..color = const Color(0xFF1F2937)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    c.drawLine(Offset(cx - r * 0.18, cy - r * 0.42),
        Offset(cx - r * 0.18, cy + r * 0.42), symbol);
    c.drawLine(Offset(cx - r * 0.34, cy - r * 0.42),
        Offset(cx + r * 0.08, cy - r * 0.42), symbol);
    c.drawLine(Offset(cx - r * 0.34, cy + r * 0.42),
        Offset(cx + r * 0.02, cy + r * 0.42), symbol);
    c.drawArc(
        Rect.fromCenter(
            center: Offset(cx + r * 0.02, cy - r * 0.16),
            width: r * 0.56,
            height: r * 0.56),
        -math.pi / 2,
        math.pi * 1.15,
        false,
        symbol);
    c.drawLine(
        Offset(cx + r * 0.22, cy - r * 0.48),
        Offset(cx + r * 0.44, cy - r * 0.26),
        Paint()
          ..color = Colors.white.withAlpha(70)
          ..strokeWidth = r * 0.08
          ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_IconPainter old) => old.type != type;
}

// Helper to get graphic icon type string
String _iconType(String categoryLabel) {
  switch (categoryLabel.toLowerCase()) {
    case 'salary':
      return 'salary';
    case 'freelance':
      return 'freelance';
    case 'gift':
      return 'gift';
    case 'investment':
      return 'investment';
    case 'food':
      return 'food';
    case 'transport':
      return 'transport';
    case 'shopping':
      return 'shopping';
    case 'health':
      return 'health';
    case 'entertainment':
      return 'entertainment';
    case 'housing':
      return 'housing';
    case 'education':
      return 'education';
    case 'subscriptions':
      return 'subscriptions';
    case 'goals':
      return 'logo';
    case 'electronics':
      return 'electronics';
    case 'vehicle':
      return 'vehicle';
    case 'travel':
      return 'travel';
    case 'home':
      return 'home';
    default:
      return 'other';
  }
}

// ═══════════════════════════════════════════════════════════
// MODELS
// ═══════════════════════════════════════════════════════════

enum TxType { income, expense }

enum IncomeSource { salary, freelance, gift, investment, other }

enum ExpenseCat {
  food,
  transport,
  shopping,
  health,
  entertainment,
  housing,
  education,
  subscriptions,
  other,
  goals
}

extension IncomeSourceExt on IncomeSource {
  String get label {
    switch (this) {
      case IncomeSource.salary:
        return 'Salary';
      case IncomeSource.freelance:
        return 'Freelance';
      case IncomeSource.gift:
        return 'Gift';
      case IncomeSource.investment:
        return 'Investment';
      case IncomeSource.other:
        return 'Other';
    }
  }

  String get emoji {
    return '';
  } // kept for compatibility

  Color get color => D.green;
}

extension ExpenseCatExt on ExpenseCat {
  String get label {
    switch (this) {
      case ExpenseCat.food:
        return 'Food';
      case ExpenseCat.transport:
        return 'Transport';
      case ExpenseCat.shopping:
        return 'Shopping';
      case ExpenseCat.health:
        return 'Health';
      case ExpenseCat.entertainment:
        return 'Entertainment';
      case ExpenseCat.housing:
        return 'Housing';
      case ExpenseCat.education:
        return 'Education';
      case ExpenseCat.subscriptions:
        return 'Subscriptions';
      case ExpenseCat.other:
        return 'Other';
      case ExpenseCat.goals:
        return 'Goals';
    }
  }

  String get emoji {
    return '';
  }

  bool get selectable => this != ExpenseCat.goals;

  Color get color {
    switch (this) {
      case ExpenseCat.food:
        return const Color(0xFFEF4444);
      case ExpenseCat.transport:
        return const Color(0xFF14B8A6);
      case ExpenseCat.shopping:
        return const Color(0xFFF97316);
      case ExpenseCat.health:
        return const Color(0xFF22C55E);
      case ExpenseCat.entertainment:
        return const Color(0xFF8B5CF6);
      case ExpenseCat.housing:
        return const Color(0xFF3B82F6);
      case ExpenseCat.education:
        return const Color(0xFFF59E0B);
      case ExpenseCat.subscriptions:
        return const Color(0xFFEC4899);
      case ExpenseCat.other:
        return const Color(0xFF94A3B8);
      case ExpenseCat.goals:
        return const Color(0xFFEAB308);
    }
  }
}

class MoneyTx {
  final String id;
  final TxType type;
  final double amount;
  final DateTime date;
  final String note;
  final String categoryLabel;
  final Color categoryColor;
  final String categoryEmoji;
  final String? receiptPath;

  MoneyTx({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.note,
    required this.categoryLabel,
    required this.categoryColor,
    required this.categoryEmoji,
    this.receiptPath,
  });

  bool get isIncome => type == TxType.income;
  bool get isExpense => type == TxType.expense;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.index,
        'amount': amount,
        'date': date.toIso8601String(),
        'note': note,
        'categoryLabel': categoryLabel,
        'categoryColor': categoryColor.value,
        'categoryEmoji': categoryEmoji,
        'receiptPath': receiptPath,
      };

  factory MoneyTx.fromJson(Map<String, dynamic> j) => MoneyTx(
        id: j['id'] as String,
        type: TxType.values[j['type'] as int],
        amount: _money((j['amount'] as num).toDouble()),
        date: DateTime.parse(j['date'] as String),
        note: j['note'] as String,
        categoryLabel: j['categoryLabel'] as String,
        categoryColor: Color(j['categoryColor'] as int),
        categoryEmoji: j['categoryEmoji'] as String,
        receiptPath: j['receiptPath'] as String?,
      );

  factory MoneyTx.income(
          {required double amount,
          required IncomeSource source,
          String note = '',
          DateTime? date}) =>
      MoneyTx(
          id: const Uuid().v4(),
          type: TxType.income,
          amount: _money(amount),
          date: date ?? DateTime.now(),
          note: note.isEmpty ? source.label : note,
          categoryLabel: source.label,
          categoryColor: D.green,
          categoryEmoji: '');

  factory MoneyTx.expense(
          {required double amount,
          required ExpenseCat cat,
          String note = '',
          DateTime? date,
          String? receipt}) =>
      MoneyTx(
          id: const Uuid().v4(),
          type: TxType.expense,
          amount: _money(amount),
          date: date ?? DateTime.now(),
          note: note.isEmpty ? cat.label : note,
          categoryLabel: cat.label,
          categoryColor: cat.color,
          categoryEmoji: '',
          receiptPath: receipt);
}

enum GoalCat { electronics, vehicle, travel, education, home, health, other }

const int _freeGoalLimit = 3;

enum PremiumPlan { free, trial, lifetime }

extension PremiumPlanExt on PremiumPlan {
  String get title {
    switch (this) {
      case PremiumPlan.free:
        return 'Free';
      case PremiumPlan.trial:
        return '3-Day Trial';
      case PremiumPlan.lifetime:
        return 'Lifetime';
    }
  }

  String get subtitle {
    switch (this) {
      case PremiumPlan.free:
        return 'Ads enabled, up to 3 goals';
      case PremiumPlan.trial:
        return 'Then 2 790 KZT per week';
      case PremiumPlan.lifetime:
        return '9 790 KZT one-time purchase';
    }
  }

  String get badgeLabel {
    switch (this) {
      case PremiumPlan.free:
        return 'Current';
      case PremiumPlan.trial:
        return 'FREE';
      case PremiumPlan.lifetime:
        return 'Popular';
    }
  }

  bool get isPremium => this != PremiumPlan.free;
}

extension GoalCatExt on GoalCat {
  String get label {
    switch (this) {
      case GoalCat.electronics:
        return 'Electronics';
      case GoalCat.vehicle:
        return 'Vehicle';
      case GoalCat.travel:
        return 'Travel';
      case GoalCat.education:
        return 'Education';
      case GoalCat.home:
        return 'Home';
      case GoalCat.health:
        return 'Health';
      case GoalCat.other:
        return 'Other';
    }
  }

  String get iconType {
    switch (this) {
      case GoalCat.electronics:
        return 'electronics';
      case GoalCat.vehicle:
        return 'vehicle';
      case GoalCat.travel:
        return 'travel';
      case GoalCat.education:
        return 'education';
      case GoalCat.home:
        return 'home';
      case GoalCat.health:
        return 'health';
      case GoalCat.other:
        return 'goal_other';
    }
  }
}

class Goal {
  final String id;
  String name;
  double targetAmount;
  double currentAmount;
  GoalCat category;
  DateTime createdAt;
  String currency;
  String? imageUrl;
  List<MoneyTx> deposits;

  Goal(
      {required this.id,
      required this.name,
      required this.targetAmount,
      this.currentAmount = 0,
      required this.category,
      required this.createdAt,
      List<MoneyTx>? deposits,
      this.currency = 'USD',
      this.imageUrl})
      : deposits = deposits ?? [];

  double get progress =>
      targetAmount > 0 ? (currentAmount / targetAmount).clamp(0.0, 1.0) : 0;
  double get remaining =>
      (targetAmount - currentAmount).clamp(0, double.infinity);
  bool get isDone => currentAmount >= targetAmount;
  int get daysSinceLastDeposit {
    if (deposits.isEmpty) return 999;
    final last =
        deposits.map((d) => d.date).reduce((a, b) => a.isAfter(b) ? a : b);
    return DateTime.now().difference(last).inDays;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'targetAmount': targetAmount,
        'currentAmount': currentAmount,
        'category': category.index,
        'createdAt': createdAt.toIso8601String(),
        'deposits': deposits.map((d) => d.toJson()).toList(),
        'currency': currency,
        'imageUrl': imageUrl,
      };
  factory Goal.fromJson(Map<String, dynamic> j) => Goal(
      id: j['id'],
      name: j['name'],
      targetAmount: _money((j['targetAmount'] as num).toDouble()),
      currentAmount: _money((j['currentAmount'] as num).toDouble()),
      category: GoalCat.values[j['category']],
      createdAt: DateTime.parse(j['createdAt']),
      deposits: (j['deposits'] as List)
          .map((d) => MoneyTx.fromJson(d as Map<String, dynamic>))
          .toList(),
      currency: j['currency'] ?? 'USD',
      imageUrl: j['imageUrl'] as String?);
}

class Profile {
  String name, email, currency, reminderTime;
  String? avatarUrl;
  bool notificationsEnabled, lightTheme;
  PremiumPlan premiumPlan;

  Profile(
      {this.name = 'User',
      this.email = '',
      this.currency = 'USD',
      this.reminderTime = '09:00',
      this.avatarUrl,
      this.notificationsEnabled = true,
      this.lightTheme = false,
      this.premiumPlan = PremiumPlan.free});

  bool get isPremium => premiumPlan.isPremium;

  Profile copyWith(
          {String? name,
          String? email,
          String? currency,
          String? reminderTime,
          String? avatarUrl,
          bool? notificationsEnabled,
          bool? lightTheme,
          PremiumPlan? premiumPlan}) =>
      Profile(
          name: name ?? this.name,
          email: email ?? this.email,
          currency: currency ?? this.currency,
          reminderTime: reminderTime ?? this.reminderTime,
          avatarUrl: avatarUrl ?? this.avatarUrl,
          notificationsEnabled:
              notificationsEnabled ?? this.notificationsEnabled,
          lightTheme: lightTheme ?? this.lightTheme,
          premiumPlan: premiumPlan ?? this.premiumPlan);

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'currency': currency,
        'reminderTime': reminderTime,
        'avatarUrl': avatarUrl,
        'notificationsEnabled': notificationsEnabled,
        'lightTheme': lightTheme,
        'premiumPlan': premiumPlan.name
      };
  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
      name: j['name'] ?? 'User',
      email: j['email'] ?? '',
      currency: j['currency'] ?? 'USD',
      reminderTime: j['reminderTime'] ?? '09:00',
      avatarUrl: j['avatarUrl'],
      notificationsEnabled: j['notificationsEnabled'] ?? true,
      lightTheme: j['lightTheme'] ?? false,
      premiumPlan: PremiumPlan.values.firstWhere(
          (plan) => plan.name == (j['premiumPlan'] ?? 'free'),
          orElse: () => PremiumPlan.free));
}

class GoalDepositOutcome {
  final String goalName;
  final double amount;
  final bool completed;
  final int? milestone;

  const GoalDepositOutcome({
    required this.goalName,
    required this.amount,
    required this.completed,
    required this.milestone,
  });
}

class AuthFailure implements Exception {
  final String message;

  const AuthFailure(this.message);

  @override
  String toString() => message;
}

enum AppNotificationKind { expense, warning, goal, info }

class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final AppNotificationKind kind;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.kind,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'kind': kind.index,
      };

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: j['id'] as String,
        title: j['title'] as String,
        body: j['body'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        kind: AppNotificationKind.values[j['kind'] as int],
      );
}

class _NotificationVisual {
  final IconData icon;
  final Color color;

  const _NotificationVisual({required this.icon, required this.color});
}

_NotificationVisual _notificationVisual(AppNotificationKind kind) {
  switch (kind) {
    case AppNotificationKind.expense:
      return const _NotificationVisual(
          icon: Icons.receipt_long_rounded, color: Color(0xFFEF4444));
    case AppNotificationKind.warning:
      return const _NotificationVisual(
          icon: Icons.warning_amber_rounded, color: Color(0xFFF59E0B));
    case AppNotificationKind.goal:
      return const _NotificationVisual(
          icon: Icons.flag_rounded, color: Color(0xFFF5E642));
    case AppNotificationKind.info:
      return const _NotificationVisual(
          icon: Icons.notifications_active_rounded, color: Color(0xFF3B82F6));
  }
}

AppNotification _normalizeNotification(AppNotification notification) {
  final hasCyrillic = RegExp(r'[А-Яа-яЁё]')
      .hasMatch('${notification.title} ${notification.body}');
  if (!hasCyrillic) return notification;

  switch (notification.kind) {
    case AppNotificationKind.expense:
      return AppNotification(
        id: notification.id,
        title: 'Expense Added',
        body: 'A new expense was added to your budget.',
        createdAt: notification.createdAt,
        kind: notification.kind,
      );
    case AppNotificationKind.warning:
      if (notification.body.contains('90%') ||
          notification.title.contains('90%')) {
        return AppNotification(
          id: notification.id,
          title: 'Warning! You have used 90% of your monthly limit.',
          body: 'Please review this category before your next purchase.',
          createdAt: notification.createdAt,
          kind: notification.kind,
        );
      }
      if (notification.title.toLowerCase().contains('баланс') ||
          notification.body.toLowerCase().contains('баланс')) {
        return AppNotification(
          id: notification.id,
          title: 'Low Balance',
          body: 'Your available balance is running low.',
          createdAt: notification.createdAt,
          kind: notification.kind,
        );
      }
      return AppNotification(
        id: notification.id,
        title: 'Budget Limit Exceeded',
        body: 'This action goes beyond one of your category limits.',
        createdAt: notification.createdAt,
        kind: notification.kind,
      );
    case AppNotificationKind.goal:
      if (notification.body.contains('100%') ||
          notification.body.toLowerCase().contains('полную сумму')) {
        return AppNotification(
          id: notification.id,
          title: 'Hooray!',
          body: 'Your savings goal is fully completed.',
          createdAt: notification.createdAt,
          kind: notification.kind,
        );
      }
      final milestone = RegExp(r'(\d{1,3})%').firstMatch(notification.body);
      if (milestone != null) {
        return AppNotification(
          id: notification.id,
          title: 'Congratulations!',
          body: 'Your savings goal is now ${milestone.group(1)}% complete.',
          createdAt: notification.createdAt,
          kind: notification.kind,
        );
      }
      return AppNotification(
        id: notification.id,
        title: 'Goal Updated',
        body: 'Your savings goal balance has been updated.',
        createdAt: notification.createdAt,
        kind: notification.kind,
      );
    case AppNotificationKind.info:
      return AppNotification(
        id: notification.id,
        title: 'Notifications Active',
        body: 'PennyWise alerts are turned on for this account.',
        createdAt: notification.createdAt,
        kind: notification.kind,
      );
  }
}

// ═══════════════════════════════════════════════════════════
// STATE
// ═══════════════════════════════════════════════════════════

class AppState extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<MoneyTx> _txs = [];
  List<Goal> _goals = [];
  List<AppNotification> _notifications = [];
  Profile _profile = Profile();
  bool _loggedIn = false;
  bool _ready = false;
  // Category spending limits: categoryLabel -> limit amount
  Map<String, double> _categoryLimits = {};

  List<MoneyTx> get txs => _txs;
  List<Goal> get goals => _goals;
  List<AppNotification> get notifications =>
      List.unmodifiable(_notifications.reversed);
  Profile get profile => _profile;
  bool get loggedIn => _loggedIn;
  bool get isReady => _ready;
  Map<String, double> get categoryLimits => _categoryLimits;
  bool get isPremium => _profile.isPremium;
  PremiumPlan get premiumPlan => _profile.premiumPlan;
  int get maxGoalsAllowed => isPremium ? 999 : _freeGoalLimit;
  int get remainingGoalSlots =>
      isPremium ? 999 : math.max(0, _freeGoalLimit - _goals.length);
  bool get hasReachedGoalLimit => !isPremium && _goals.length >= _freeGoalLimit;
  String? get _uid => _auth.currentUser?.uid;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _txCollection(String uid) =>
      _userDoc(uid).collection('transactions');

  CollectionReference<Map<String, dynamic>> _goalCollection(String uid) =>
      _userDoc(uid).collection('goals');

  CollectionReference<Map<String, dynamic>> _notificationCollection(
          String uid) =>
      _userDoc(uid).collection('notifications');

  CollectionReference<Map<String, dynamic>> _uploadCollection(String uid) =>
      _userDoc(uid).collection('uploads');

  double _sumTxAmounts(Iterable<MoneyTx> txs) =>
      _sumMoney(txs.map((t) => t.amount));

  List<MoneyTx> _monthTxs(DateTime? month) {
    final m = month ?? DateTime.now();
    return _txs
        .where((t) => t.date.month == m.month && t.date.year == m.year)
        .toList();
  }

  List<MoneyTx> get thisMonthTxs => _monthTxs(null);

  double get totalIncome =>
      _sumTxAmounts(thisMonthTxs.where((t) => t.isIncome));
  double get totalExpenses =>
      _sumTxAmounts(thisMonthTxs.where((t) => t.isExpense));
  double get monthSpent => totalExpenses;
  double get monthNet => _money(totalIncome - totalExpenses);
  double get totalGoalsSaved => _sumMoney(_goals.map((g) => g.currentAmount));

  double get allTimeIncome => _sumTxAmounts(_txs.where((t) => t.isIncome));
  double get allTimeExpenses => _sumTxAmounts(_txs.where((t) => t.isExpense));
  // totalGoalsSaved is NOT subtracted here — goal deposits are tracked separately.
  // When user deposits to a goal, we add an expense tx so it IS reflected in allTimeExpenses.
  double get balance => _money(allTimeIncome - allTimeExpenses);

  // Suggested limit per category based on income (30% of monthly income split by active cats)
  double suggestedLimitForCategory(String catLabel) {
    final catMap = expensesByCategory;
    final activeCats = catMap.length > 0 ? catMap.length : 1;
    final base = totalIncome * 0.7; // 70% of income for expenses
    // Weight by historical spend ratio
    final total = _sumMoney(catMap.values);
    final catSpend = catMap[catLabel] ?? 0;
    if (total > 0 && catSpend > 0) {
      return _money((catSpend / total) * base * 1.1); // 10% buffer
    }
    return _money(base / activeCats);
  }

  Map<String, double> get expensesByCategory {
    final map = <String, int>{};
    for (final t in thisMonthTxs.where((t) => t.isExpense)) {
      map[t.categoryLabel] =
          (map[t.categoryLabel] ?? 0) + _moneyUnits(t.amount);
    }
    return map.map((key, value) => MapEntry(key, _moneyFromUnits(value)));
  }

  // Income by source for breakdown
  Map<String, double> get incomeBySource {
    final map = <String, int>{};
    for (final t in thisMonthTxs.where((t) => t.isIncome)) {
      map[t.categoryLabel] =
          (map[t.categoryLabel] ?? 0) + _moneyUnits(t.amount);
    }
    return map.map((key, value) => MapEntry(key, _moneyFromUnits(value)));
  }

  // Monthly history with flexible range
  List<Map<String, dynamic>> monthlyHistoryRange(int months) {
    final result = <Map<String, dynamic>>[];
    for (int i = months - 1; i >= 0; i--) {
      final now = DateTime.now();
      final m = DateTime(now.year, now.month - i);
      final txs = _monthTxs(m);
      result.add({
        'label': months <= 3
            ? DateFormat('MMM d').format(m)
            : DateFormat('MMM').format(m),
        'month': m,
        'income': _sumTxAmounts(txs.where((t) => t.isIncome)),
        'expense': _sumTxAmounts(txs.where((t) => t.isExpense)),
      });
    }
    return result;
  }

  // 7-day daily history
  List<Map<String, dynamic>> get dailyHistory7 {
    final result = <Map<String, dynamic>>[];
    for (int i = 6; i >= 0; i--) {
      final day = DateTime.now().subtract(Duration(days: i));
      final txs = _txs
          .where((t) =>
              t.date.year == day.year &&
              t.date.month == day.month &&
              t.date.day == day.day)
          .toList();
      result.add({
        'label': DateFormat('E').format(day),
        'income': _sumTxAmounts(txs.where((t) => t.isIncome)),
        'expense': _sumTxAmounts(txs.where((t) => t.isExpense)),
      });
    }
    return result;
  }

  List<Map<String, dynamic>> get monthlyHistory => monthlyHistoryRange(6);

  AppState() {
    _load();
  }

  String _nameFromEmail(String email) {
    final localPart = email.contains('@') ? email.split('@').first : email;
    if (localPart.isEmpty) return 'User';
    return localPart[0].toUpperCase() + localPart.substring(1);
  }

  void _syncProfileFromUser(User? user, {String? preferredName}) {
    if (user == null) return;
    final email = user.email ?? _profile.email;
    final photoUrl = user.photoURL?.trim();
    final trimmedPreferred = preferredName?.trim();
    final displayName = user.displayName?.trim();
    final resolvedName =
        (trimmedPreferred != null && trimmedPreferred.isNotEmpty)
            ? trimmedPreferred
            : (displayName != null && displayName.isNotEmpty)
                ? displayName
                : email.isNotEmpty
                    ? _nameFromEmail(email)
                    : _profile.name;
    _profile = _profile.copyWith(
      name: resolvedName,
      email: email,
    );
    _profile.avatarUrl =
        (photoUrl != null && photoUrl.isNotEmpty) ? photoUrl : null;
  }

  AuthFailure _mapAuthError(FirebaseAuthException e, {required bool isLogin}) {
    switch (e.code) {
      case 'invalid-email':
        return const AuthFailure('There is an error in the email.');
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return const AuthFailure('There is an error in the email or password.');
      case 'email-already-in-use':
        return const AuthFailure(
            'This email is already registered. Try signing in instead.');
      case 'weak-password':
        return const AuthFailure(
            'There is an error in the password. Use at least 6 characters.');
      case 'account-exists-with-different-credential':
        return const AuthFailure(
            'This email already uses a different sign-in method.');
      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
        return const AuthFailure('Google sign-in was cancelled.');
      case 'popup-blocked':
        return const AuthFailure(
            'The Google sign-in popup was blocked by the browser.');
      case 'operation-not-allowed':
        // This happens when the Firebase project hasn't enabled the
        // corresponding auth provider (for example: Email/Password).
        // Return a more actionable message so testers know where to look.
        return AuthFailure(isLogin
            ? 'This sign-in method is not enabled in Firebase. Enable it in Firebase Console → Authentication → Sign-in method.'
            : 'This registration method is not enabled in Firebase. Enable Email/Password in Firebase Console → Authentication → Sign-in method.');
      case 'network-request-failed':
        return const AuthFailure('Network error. Please try again.');
      default:
        return AuthFailure(
            e.message ?? 'Authentication failed. Please try again.');
    }
  }

  void _applyCloudProfile(Map<String, dynamic> rawProfile) {
    final remoteProfile = Profile.fromJson(rawProfile);
    _profile = _profile.copyWith(
      name: remoteProfile.name,
      email: remoteProfile.email,
      currency: remoteProfile.currency,
      reminderTime: remoteProfile.reminderTime,
      notificationsEnabled: remoteProfile.notificationsEnabled,
      lightTheme: remoteProfile.lightTheme,
      premiumPlan: remoteProfile.premiumPlan,
    );
    _profile.avatarUrl = remoteProfile.avatarUrl;
  }

  Future<void> _syncUserDocToCloud() async {
    final uid = _uid;
    if (uid == null) return;
    await _userDoc(uid).set({
      'profile': _profile.toJson(),
      'categoryLimits': _categoryLimits,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> _migrateLocalDataToCloud() async {
    final uid = _uid;
    if (uid == null) return;
    await _syncUserDocToCloud();
    final batch = _firestore.batch();
    for (final tx in _txs) {
      batch.set(_txCollection(uid).doc(tx.id), tx.toJson());
    }
    for (final goal in _goals) {
      batch.set(_goalCollection(uid).doc(goal.id), goal.toJson());
    }
    for (final notification in _notifications) {
      batch.set(_notificationCollection(uid).doc(notification.id),
          notification.toJson());
    }
    await batch.commit();
  }

  Future<void> _loadCloudData({bool allowMigration = true}) async {
    final uid = _uid;
    if (uid == null) return;

    final userSnap = await _userDoc(uid).get();
    final txSnap = await _txCollection(uid).orderBy('date').get();
    final goalSnap = await _goalCollection(uid).orderBy('createdAt').get();
    final notificationSnap =
        await _notificationCollection(uid).orderBy('createdAt').get();

    final remoteHasData = userSnap.exists ||
        txSnap.docs.isNotEmpty ||
        goalSnap.docs.isNotEmpty ||
        notificationSnap.docs.isNotEmpty;
    final localHasData = _txs.isNotEmpty ||
        _goals.isNotEmpty ||
        _notifications.isNotEmpty ||
        _categoryLimits.isNotEmpty;

    if (!remoteHasData && allowMigration && localHasData) {
      await _migrateLocalDataToCloud();
      await _loadCloudData(allowMigration: false);
      return;
    }

    if (userSnap.data()?['profile'] is Map) {
      _applyCloudProfile(
          Map<String, dynamic>.from(userSnap.data()!['profile'] as Map));
    }

    final rawLimits = userSnap.data()?['categoryLimits'];
    _categoryLimits = rawLimits is Map
        ? rawLimits.map((key, value) => MapEntry(key.toString(),
            value is num ? value.toDouble() : double.tryParse('$value') ?? 0))
        : <String, double>{};

    _txs = txSnap.docs
        .map((doc) => MoneyTx.fromJson(Map<String, dynamic>.from(doc.data())))
        .toList();
    _goals = goalSnap.docs
        .map((doc) => Goal.fromJson(Map<String, dynamic>.from(doc.data())))
        .toList();
    _notifications = notificationSnap.docs
        .map((doc) =>
            AppNotification.fromJson(Map<String, dynamic>.from(doc.data())))
        .map(_normalizeNotification)
        .toList();

    _syncProfileFromUser(_auth.currentUser);
  }

  Future<String> uploadUserFile(
      {required Uint8List bytes,
      required String folder,
      required String fileName,
      String? contentType}) async {
    final uid = _uid;
    if (uid == null) {
      throw const AuthFailure('Sign in first to upload a file.');
    }
    if (_cloudinaryCloudName == 'YOUR_CLOUD_NAME' ||
        _cloudinaryCloudName.trim().isEmpty) {
      throw const AuthFailure(
          'Add your real Cloudinary cloud name in lib/main.dart first.');
    }

    final upload = await uploadImageToCloudinary(
      bytes: bytes,
      fileName: fileName,
      cloudName: _cloudinaryCloudName,
      uploadPreset: _cloudinaryUploadPreset,
      contentType: contentType,
    );

    await _uploadCollection(uid).add({
      'url': upload.secureUrl,
      'publicId': upload.publicId,
      'fileName': fileName,
      'folder': folder,
      'contentType': contentType,
      'provider': 'cloudinary',
      'status': 'real_data',
      'createdAt': FieldValue.serverTimestamp(),
    });

    return upload.secureUrl;
  }

  Future<void> deleteStorageFileByUrl(String? url) async {
    if (url == null || url.isEmpty) return;
    // Unsigned Cloudinary uploads cannot be safely deleted from a client-only app.
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final prof = p.getString('profile');
    if (prof != null)
      _profile = Profile.fromJson(jsonDecode(prof) as Map<String, dynamic>);
    final t = p.getString('txs');
    _txs = t != null
        ? (jsonDecode(t) as List)
            .map((e) => MoneyTx.fromJson(e as Map<String, dynamic>))
            .toList()
        : [];
    final g = p.getString('goals');
    _goals = g != null
        ? (jsonDecode(g) as List)
            .map((e) => Goal.fromJson(e as Map<String, dynamic>))
            .toList()
        : [];
    final cl = p.getString('categoryLimits');
    if (cl != null) {
      final decoded = jsonDecode(cl) as Map<String, dynamic>;
      _categoryLimits =
          decoded.map((k, v) => MapEntry(k, (v as num).toDouble()));
    }
    final n = p.getString('notifications');
    _notifications = n != null
        ? (jsonDecode(n) as List)
            .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
            .map(_normalizeNotification)
            .toList()
        : [];
    final user = _auth.currentUser;
    _loggedIn = user != null;
    _syncProfileFromUser(user);
    if (_loggedIn) {
      await _loadCloudData();
    }
    NotificationService.setEnabled(_profile.notificationsEnabled);
    await _save();
    _ready = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('txs', jsonEncode(_txs.map((t) => t.toJson()).toList()));
    await p.setString(
        'goals', jsonEncode(_goals.map((g) => g.toJson()).toList()));
    await p.setString('profile', jsonEncode(_profile.toJson()));
    await p.setBool('loggedIn', _loggedIn);
    await p.setString('categoryLimits', jsonEncode(_categoryLimits));
    await p.setString('notifications',
        jsonEncode(_notifications.map((n) => n.toJson()).toList()));
  }

  Future<void> login(String email, String password) async {
    final cleanEmail = email.trim();
    // Trim password to avoid accidental leading/trailing spaces from copy/paste.
    // We do not log the password itself for security — only its length and whether
    // trimming changed it.
    final cleanPassword = password.trim();
    if (cleanEmail.isEmpty) {
      throw const AuthFailure('There is an error in the email.');
    }
    if (cleanPassword.isEmpty) {
      throw const AuthFailure('There is an error in the password.');
    }
    try {
      // Small diagnostic info to help debug invalid-credential without revealing
      // sensitive data.
    // Small diagnostic info to help debug invalid-credential without revealing
    // sensitive data.
    // ignore: avoid_print
    print('login(): email=$cleanEmail, passwordLength=${password.length}, trimmed=${password!=cleanPassword}');
      final cred = await _auth.signInWithEmailAndPassword(
          email: cleanEmail, password: cleanPassword);
      _loggedIn = true;
      _syncProfileFromUser(cred.user);
      await _loadCloudData();
      NotificationService.setEnabled(_profile.notificationsEnabled);
      await _syncUserDocToCloud();
      await _save();
      notifyListeners();
    } on FirebaseAuthException catch (e) {
      // Log for debugging
      // ignore: avoid_print
      // include the underlying code/message so users (and logs) can show more detail
      // ignore: avoid_print
      print('login() FirebaseAuthException: code=${e.code}, message=${e.message}');
      final mapped = _mapAuthError(e, isLogin: true);
      throw AuthFailure('${mapped.message} (${e.code}) ${e.message ?? ''}');
    }
  }

  Future<void> register(String name, String email, String password) async {
    // Name is optional: if empty we'll infer a display name from the email.
    final cleanName = name.trim();
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty) {
      throw const AuthFailure('There is an error in the email.');
    }
    final cleanPassword = password.trim();
    if (cleanPassword.isEmpty) {
      throw const AuthFailure('There is an error in the password.');
    }
    // Use trimmed length when enforcing minimum length so we don't allow
    // passwords that are only whitespace or that accidentally include
    // leading/trailing spaces to bypass the length check.
    if (cleanPassword.length < 6) {
      throw const AuthFailure(
          'There is an error in the password. Use at least 6 characters.');
    }
    try {
      // Attempt to create a new email/password account. If the email is
      // already in use, we'll attempt a sensible fallback (sign in with the
      // provided credentials or send a password reset) rather than blocking
      // the user.
      // ignore: avoid_print
      print('register(): email=$cleanEmail, passwordLength=${password.length}, trimmed=${password!=cleanPassword}');
      final cred = await _auth.createUserWithEmailAndPassword(
          email: cleanEmail, password: cleanPassword);

      // If a name was provided, set it; otherwise rely on email-derived name.
      if (cleanName.isNotEmpty) {
        await cred.user?.updateDisplayName(cleanName);
      }

      // Send an email verification so the user gets a confirmation message.
      try {
        await cred.user?.sendEmailVerification();
      } catch (err) {
        // ignore: avoid_print
        print('sendEmailVerification failed: $err');
      }

      // Reload current user state to ensure displayName is applied.
      await (_auth.currentUser ?? cred.user)?.reload();
      _loggedIn = true;
      _syncProfileFromUser(_auth.currentUser ?? cred.user,
          preferredName: cleanName.isNotEmpty ? cleanName : null);
      _txs = [];
      _goals = [];
      _notifications = [];
      _categoryLimits = {};
      NotificationService.setEnabled(_profile.notificationsEnabled);
      await _syncUserDocToCloud();
      await _save();
      notifyListeners();
    } on FirebaseAuthException catch (e) {
      // If Email/Password auth is disabled in Firebase Console this error
      // will surface as 'operation-not-allowed'. Surface a clear message
      // so the operator/tester can enable it.
      // ignore: avoid_print
      print('register() FirebaseAuthException: code=${e.code}, message=${e.message}');
      if (e.code == 'operation-not-allowed') {
        throw const AuthFailure(
            'Email/Password authentication is disabled for this Firebase project. Enable it in Firebase Console → Authentication → Sign-in method.');
      }
      // If the email is already in use, try to sign the user in with the
      // provided password. If that fails due to wrong password, send a
      // password reset email so the user can set a password and then sign in.
      // This makes the flow more forgiving ("без всяких ограничений").
      if (e.code == 'email-already-in-use') {
        try {
          final signinCred = await _auth.signInWithEmailAndPassword(
              email: cleanEmail, password: cleanPassword);
          // If sign-in succeeded, treat as logged in.
          _loggedIn = true;
          _syncProfileFromUser(signinCred.user);
          await _loadCloudData();
          NotificationService.setEnabled(_profile.notificationsEnabled);
          await _syncUserDocToCloud();
          await _save();
          notifyListeners();
          return;
        } on FirebaseAuthException catch (inner) {
          // If the password is wrong, send a password reset email so the
          // user can recover access.
          if (inner.code == 'wrong-password') {
            try {
              await _auth.sendPasswordResetEmail(email: cleanEmail);
            } catch (resetErr) {
              // ignore: avoid_print
              print('sendPasswordResetEmail failed: $resetErr');
            }
            throw const AuthFailure(
                'An account with this email already exists. A password reset email has been sent.');
          }
          final mappedInner = _mapAuthError(inner, isLogin: false);
          throw AuthFailure('${mappedInner.message} (${inner.code}) ${inner.message ?? ''}');
        }
      }
      final mapped = _mapAuthError(e, isLogin: false);
      throw AuthFailure('${mapped.message} (${e.code}) ${e.message ?? ''}');
    }
  }

  Future<void> logout() async {
    final preservedTheme = _profile.lightTheme;
    final preservedNotifications = _profile.notificationsEnabled;
    final preservedCurrency = _profile.currency;
    final preservedReminder = _profile.reminderTime;
    await _auth.signOut();
    _loggedIn = false;
    _txs = [];
    _goals = [];
    _notifications = [];
    _categoryLimits = {};
    _profile = Profile(
      currency: preservedCurrency,
      reminderTime: preservedReminder,
      notificationsEnabled: preservedNotifications,
      lightTheme: preservedTheme,
    );
    NotificationService.setEnabled(_profile.notificationsEnabled);
    await _save();
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        // Web flow: popup
        final provider = GoogleAuthProvider()
          ..setCustomParameters({'prompt': 'select_account'});
        final cred = await _auth.signInWithPopup(provider);
        _loggedIn = true;
        _syncProfileFromUser(cred.user);
      } else {
        // Mobile flow: use google_sign_in package + Firebase credential
        final googleUser = await GoogleSignIn().signIn();
        if (googleUser == null) {
          throw const AuthFailure('Google sign-in was cancelled.');
        }
        final googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        final cred = await _auth.signInWithCredential(credential);
        _loggedIn = true;
        _syncProfileFromUser(cred.user);
      }

      // common post-sign-in work
      await _loadCloudData();
      NotificationService.setEnabled(_profile.notificationsEnabled);
      await _syncUserDocToCloud();
      await _save();
      notifyListeners();
    } on FirebaseAuthException catch (e) {
      // Log for debugging
      // ignore: avoid_print
      print('signInWithGoogle() FirebaseAuthException: code=${e.code}, message=${e.message}');
      throw _mapAuthError(e, isLogin: true);
    } on PlatformException catch (e) {
      throw AuthFailure(e.message ?? 'Platform error during Google sign-in.');
    } catch (e) {
      // Generic fallback
      throw AuthFailure(e.toString());
    }
  }

  Future<void> sendPasswordReset(String email) async {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty) {
      throw const AuthFailure('Enter your email first.');
    }
    try {
      await _auth.sendPasswordResetEmail(email: cleanEmail);
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e, isLogin: true);
    }
  }

  Future<void> addTx(MoneyTx tx) async {
    _txs.add(tx);
    final uid = _uid;
    if (uid != null) {
      await _txCollection(uid).doc(tx.id).set(tx.toJson());
    }
    await _save();
    notifyListeners();
  }

  Future<void> deleteTx(String id) async {
    final tx = _txs.where((t) => t.id == id).toList();
    _txs.removeWhere((t) => t.id == id);
    final uid = _uid;
    if (uid != null) {
      await _txCollection(uid).doc(id).delete();
    }
    await deleteStorageFileByUrl(tx.isEmpty ? null : tx.first.receiptPath);
    await _save();
    notifyListeners();
  }

  Future<bool> addGoal(Goal g) async {
    if (hasReachedGoalLimit) return false;
    _goals.add(g);
    final uid = _uid;
    if (uid != null) {
      await _goalCollection(uid).doc(g.id).set(g.toJson());
    }
    await _save();
    notifyListeners();
    return true;
  }

  Future<void> deleteGoal(String id) async {
    final goal = _goals.where((g) => g.id == id).toList();
    _goals.removeWhere((g) => g.id == id);
    final uid = _uid;
    if (uid != null) {
      await _goalCollection(uid).doc(id).delete();
    }
    await deleteStorageFileByUrl(goal.isEmpty ? null : goal.first.imageUrl);
    await _save();
    notifyListeners();
  }

  Future<void> updateProfile(Profile p) async {
    _profile = p.copyWith(email: _auth.currentUser?.email ?? p.email);
    final currentUser = _auth.currentUser;
    if (currentUser != null && _profile.name.trim().isNotEmpty) {
      await currentUser.updateDisplayName(_profile.name.trim());
      await currentUser.reload();
      _syncProfileFromUser(_auth.currentUser, preferredName: _profile.name);
    }
    NotificationService.setEnabled(p.notificationsEnabled);
    if (_profile.notificationsEnabled) {
      await ensureBrowserNotificationPermission();
    }
    await _syncUserDocToCloud();
    await _save();
    notifyListeners();
  }

  Future<void> setPremiumPlan(PremiumPlan plan) async {
    _profile = _profile.copyWith(premiumPlan: plan);
    await _syncUserDocToCloud();
    await _save();
    notifyListeners();
  }

  Future<void> cancelPremium() async {
    _profile = _profile.copyWith(premiumPlan: PremiumPlan.free);
    await _syncUserDocToCloud();
    await _save();
    notifyListeners();
  }

  Future<void> setCategoryLimit(String catLabel, double limit) async {
    _categoryLimits[catLabel] = _money(limit);
    await _syncUserDocToCloud();
    await _save();
    notifyListeners();
  }

  Future<void> removeCategoryLimit(String catLabel) async {
    _categoryLimits.remove(catLabel);
    await _syncUserDocToCloud();
    await _save();
    notifyListeners();
  }

  Goal goalById(String id) => _goals.firstWhere((g) => g.id == id);

  Goal? goalByIdOrNull(String id) {
    for (final goal in _goals) {
      if (goal.id == id) return goal;
    }
    return null;
  }

  Future<GoalDepositOutcome> depositToGoal(
      String goalId, double amount, String note) async {
    final goal = _goals.firstWhere((g) => g.id == goalId);
    final safeAmount = _money(amount);
    final progressBefore = goal.progress;
    final depositTx = MoneyTx.income(
        amount: safeAmount,
        source: IncomeSource.other,
        note: note.isEmpty ? 'Goal deposit: ${goal.name}' : note,
        date: DateTime.now());
    goal.deposits.add(depositTx);
    goal.currentAmount = _money(goal.currentAmount + safeAmount);
    // Add expense to main transactions so balance decreases
    final expTx = MoneyTx.expense(
        amount: safeAmount,
        cat: ExpenseCat.goals,
        note: note.isEmpty ? 'Goal: ${goal.name}' : note,
        date: DateTime.now());
    _txs.add(expTx);
    final progressAfter = goal.progress;
    final uid = _uid;
    if (uid != null) {
      final batch = _firestore.batch();
      batch.set(_goalCollection(uid).doc(goal.id), goal.toJson());
      batch.set(_txCollection(uid).doc(expTx.id), expTx.toJson());
      await batch.commit();
    }
    await _save();
    notifyListeners();
    return GoalDepositOutcome(
      goalName: goal.name,
      amount: safeAmount,
      completed: goal.isDone,
      milestone: _milestoneReached(progressBefore, progressAfter),
    );
  }

  Future<void> updateGoal(Goal goal) async {
    final i = _goals.indexWhere((g) => g.id == goal.id);
    if (i != -1) {
      _goals[i] = goal;
      final uid = _uid;
      if (uid != null) {
        await _goalCollection(uid).doc(goal.id).set(goal.toJson());
      }
      await _save();
      notifyListeners();
    }
  }

  Future<void> addNotification(AppNotification notification) async {
    _notifications.add(notification);
    List<AppNotification> removed = const [];
    if (_notifications.length > 50) {
      removed = _notifications.sublist(0, _notifications.length - 50);
      _notifications = _notifications.sublist(_notifications.length - 50);
    }
    final uid = _uid;
    if (uid != null) {
      await _notificationCollection(uid)
          .doc(notification.id)
          .set(notification.toJson());
      if (removed.isNotEmpty) {
        final batch = _firestore.batch();
        for (final item in removed) {
          batch.delete(_notificationCollection(uid).doc(item.id));
        }
        await batch.commit();
      }
    }
    await _save();
    notifyListeners();
  }

  Future<void> clearNotifications() async {
    final uid = _uid;
    if (uid != null && _notifications.isNotEmpty) {
      final batch = _firestore.batch();
      for (final item in _notifications) {
        batch.delete(_notificationCollection(uid).doc(item.id));
      }
      await batch.commit();
    }
    _notifications.clear();
    await _save();
    notifyListeners();
  }
}

// ═══════════════════════════════════════════════════════════
// NOTIFICATION SERVICE
// ═══════════════════════════════════════════════════════════

class NotificationService {
  static bool _enabled = true;

  static void setEnabled(bool v) => _enabled = v;

  static void showExpenseNotification(
      BuildContext context, String category, double amount, String currency) {
    if (!_enabled) return;
    _show(
      context,
      'Expense Added',
      '${_moneyLabel(currency, amount, currencyLast: true)} was added to "$category".',
      kind: AppNotificationKind.expense,
    );
  }

  static void showLimitWarning(BuildContext context, String category,
      double spent, double limit, String currency) {
    if (!_enabled) return;
    final exceededBy = _money(spent - limit);
    _show(
      context,
      'Budget Limit Exceeded',
      'This purchase puts "$category" over its limit by ${_moneyLabel(currency, exceededBy, currencyLast: true)}.',
      kind: AppNotificationKind.warning,
    );
  }

  static void showBudgetThreshold(BuildContext context, String category,
      double spent, double limit, String currency) {
    if (!_enabled) return;
    final remaining = math.max(0.0, _money(limit - spent)).toDouble();
    _show(
      context,
      'Warning! You have used 90% of your monthly limit.',
      'Only ${_moneyLabel(currency, remaining, currencyLast: true)} left in "$category".',
      kind: AppNotificationKind.warning,
    );
  }

  static void showLowBalance(
      BuildContext context, double balance, String currency) {
    if (!_enabled) return;
    _show(
      context,
      'Low Balance',
      'Your total balance is now ${_moneyLabel(currency, balance, currencyLast: true)}.',
      kind: AppNotificationKind.warning,
    );
  }

  static void showGoalDeposit(
      BuildContext context, String goalName, double amount, String currency) {
    if (!_enabled) return;
    _show(
      context,
      'Goal Updated',
      '${_moneyLabel(currency, amount, currencyLast: true)} was added to "$goalName".',
      kind: AppNotificationKind.goal,
    );
  }

  static void showGoalMilestone(
      BuildContext context, String goalName, int milestone) {
    if (!_enabled) return;
    final body = switch (milestone) {
      25 => 'Your goal "$goalName" is now 25% complete. Great start.',
      50 =>
        'Congratulations! Your goal "$goalName" is 50% complete. You are halfway there.',
      75 =>
        'Amazing! Your goal "$goalName" is 75% complete. The finish line is close.',
      _ => 'Your goal "$goalName" is now $milestone% complete.',
    };
    _show(context, 'Congratulations!', body, kind: AppNotificationKind.goal);
  }

  static void showGoalComplete(BuildContext context, String goalName) {
    if (!_enabled) return;
    _show(
      context,
      'Hooray!',
      'You saved the full amount for "$goalName". Time to plan your trip, purchase, or celebration.',
      kind: AppNotificationKind.goal,
    );
  }

  static void showInfo(BuildContext context, String title, String body) =>
      _show(context, title, body, kind: AppNotificationKind.info);

  static void _show(BuildContext context, String title, String body,
      {required AppNotificationKind kind}) {
    final visual = _notificationVisual(kind);
    _record(context, title, body, kind);
    _showSystemNotification(title, body);
    final c = context.app;
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
        builder: (_) => Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 16,
              right: 16,
              child: Material(
                color: Colors.transparent,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutBack,
                  builder: (_, v, child) => Transform.translate(
                      offset: Offset(0, -20 * (1 - v)),
                      child: Opacity(opacity: v.clamp(0, 1), child: child)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: c.dialog,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: visual.color.withAlpha(180), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                            color: visual.color.withAlpha(60),
                            blurRadius: 20,
                            offset: const Offset(0, 4))
                      ],
                    ),
                    child: Row(children: [
                      Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                              color: visual.color.withAlpha(24),
                              borderRadius: BorderRadius.circular(10)),
                          child:
                              Icon(visual.icon, color: visual.color, size: 20)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                            Text(title,
                                style: TextStyle(
                                    color: visual.color,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13)),
                            Text(body,
                                style:
                                    TextStyle(color: c.textSec, fontSize: 12)),
                          ])),
                    ]),
                  ),
                ),
              ),
            ));
    overlay.insert(entry);
    Future.delayed(const Duration(seconds: 3), () {
      try {
        entry.remove();
      } catch (_) {}
    });
  }

  static void _showSystemNotification(String title, String body) {
    ensureBrowserNotificationPermission().then((granted) {
      if (granted) {
        showBrowserSystemNotification(title, body);
      }
    });
  }

  static void _record(BuildContext context, String title, String body,
      AppNotificationKind kind) {
    try {
      context.read<AppState>().addNotification(AppNotification(
            id: const Uuid().v4(),
            title: title,
            body: body,
            createdAt: DateTime.now(),
            kind: kind,
          ));
    } catch (_) {}
  }
}

// ═══════════════════════════════════════════════════════════
// THEME
// ═══════════════════════════════════════════════════════════

ThemeData _theme() => ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: D.bg,
      colorScheme: const ColorScheme.dark(
          primary: D.yellow,
          secondary: D.green,
          surface: D.surface,
          onSurface: D.textPri),
      appBarTheme: const AppBarTheme(
          backgroundColor: D.bg,
          foregroundColor: D.textPri,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
              color: D.textPri, fontSize: 16, fontWeight: FontWeight.w700)),
      textTheme: const TextTheme(bodyMedium: TextStyle(color: D.textPri)),
      cardColor: D.card,
      dividerColor: D.border,
      dialogTheme: const DialogThemeData(
          backgroundColor: D.card, surfaceTintColor: Colors.transparent),
      bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: D.card,
          modalBackgroundColor: D.card,
          surfaceTintColor: Colors.transparent),
    );

ThemeData _lightTheme() => ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF7F3E8),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFFF5E642),
        secondary: Color(0xFF22C55E),
        surface: Color(0xFFFFFDF8),
        onSurface: Color(0xFF17212B),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF7F3E8),
        foregroundColor: Color(0xFF17212B),
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
            color: Color(0xFF17212B),
            fontSize: 16,
            fontWeight: FontWeight.w700),
      ),
      textTheme:
          const TextTheme(bodyMedium: TextStyle(color: Color(0xFF17212B))),
      cardColor: const Color(0xFFFFFFFF),
      dividerColor: const Color(0xFFE7DFC5),
      dialogTheme: const DialogThemeData(
          backgroundColor: Color(0xFFFFFBF4),
          surfaceTintColor: Colors.transparent),
      bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: Color(0xFFFFFBF4),
          modalBackgroundColor: Color(0xFFFFFBF4),
          surfaceTintColor: Colors.transparent),
    );

// ═══════════════════════════════════════════════════════════
// MAIN
// ═══════════════════════════════════════════════════════════

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light));
  runApp(ChangeNotifierProvider(
      create: (_) => AppState(), child: const PennyWiseApp()));
}

class PennyWiseApp extends StatelessWidget {
  const PennyWiseApp({super.key});
  @override
  Widget build(BuildContext context) => Consumer<AppState>(builder: (_, s, __) {
        final isLight = s.profile.lightTheme;
        SystemChrome.setSystemUIOverlayStyle(
          SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness:
                isLight ? Brightness.dark : Brightness.light,
            statusBarBrightness: isLight ? Brightness.light : Brightness.dark,
          ),
        );

        return MaterialApp(
          title: 'PennyWise',
          debugShowCheckedModeBanner: false,
          theme: _lightTheme(),
          darkTheme: _theme(),
          themeMode: isLight ? ThemeMode.light : ThemeMode.dark,
          home: !s.isReady
              ? const LaunchScreen()
              : s.loggedIn
                  ? const Shell()
                  : const LoginScreen(),
        );
      });
}

class LaunchScreen extends StatelessWidget {
  const LaunchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.app;
    return Scaffold(
      backgroundColor: c.bg,
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              color: c.yellow,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                    color: c.glow, blurRadius: 28, offset: const Offset(0, 10))
              ],
            ),
            child: const Center(child: AppIcon('logo', size: 50)),
          ),
          const SizedBox(height: 18),
          Text('PennyWise',
              style: TextStyle(
                  color: c.textPri, fontSize: 24, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.8,
              color: c.yellowDark,
            ),
          ),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// SHELL  — FAB removed
// ═══════════════════════════════════════════════════════════

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _idx = 0;
  static const _screens = [
    HomeScreen(),
    StatsScreen(),
    GoalsScreen(),
    SettingsScreen()
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.app;
    return Consumer<AppState>(
      builder: (_, s, __) => Scaffold(
        body: Column(
          children: [
            Expanded(child: IndexedStack(index: _idx, children: _screens)),
            if (!s.isPremium)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                child: _AdBannerCard(
                  variant: _idx,
                  onTap: () => _openPremiumAccess(context),
                ),
              ),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: c.nav,
            border: Border(top: BorderSide(color: c.border, width: 1)),
          ),
          child: SafeArea(
              child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NB(
                      icon: Icons.home_outlined,
                      activeIcon: Icons.home,
                      label: 'Home',
                      active: _idx == 0,
                      onTap: () => setState(() => _idx = 0)),
                  _NB(
                      icon: Icons.bar_chart_outlined,
                      activeIcon: Icons.bar_chart,
                      label: 'Stats',
                      active: _idx == 1,
                      onTap: () => setState(() => _idx = 1)),
                  _NB(
                      icon: Icons.savings_outlined,
                      activeIcon: Icons.savings,
                      label: 'Goals',
                      active: _idx == 2,
                      onTap: () => setState(() => _idx = 2)),
                  _NB(
                      icon: Icons.settings_outlined,
                      activeIcon: Icons.settings,
                      label: 'Profile',
                      active: _idx == 3,
                      onTap: () => setState(() => _idx = 3)),
                ]),
          )),
        ),
      ),
    );
  }
}

class _NB extends StatelessWidget {
  final IconData icon, activeIcon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _NB(
      {required this.icon,
      required this.activeIcon,
      required this.label,
      required this.active,
      required this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = context.app;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
            color: active ? c.yellow.withAlpha(30) : Colors.transparent,
            borderRadius: BorderRadius.circular(14)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(active ? activeIcon : icon,
              color: active ? c.yellowDark : c.textMut, size: 22),
          const SizedBox(height: 3),
          Text(label,
              style: TextStyle(
                  color: active ? c.yellowDark : c.textMut,
                  fontSize: 10,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// LOGIN
// ═══════════════════════════════════════════════════════════

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginState();
}

class _LoginState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  bool _isLogin = true, _loading = false, _obscure = true;
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  late final AnimationController _ac = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..forward();
  late final Animation<double> _fade =
      CurvedAnimation(parent: _ac, curve: Curves.easeOut);

  @override
  void dispose() {
    _ac.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      final s = context.read<AppState>();
      if (_isLogin) {
        await s.login(_emailCtrl.text.trim(), _passCtrl.text);
      } else {
        await s.register(
            _nameCtrl.text.trim(), _emailCtrl.text.trim(), _passCtrl.text);
      }
    } catch (e) {
      if (mounted) {
        final message = e is AuthFailure ? e.message : '$e';
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message), backgroundColor: D.red));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submitGoogle() async {
    setState(() => _loading = true);
    try {
      await context.read<AppState>().signInWithGoogle();
    } catch (e) {
      if (mounted) {
        final message = e is AuthFailure ? e.message : '$e';
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message), backgroundColor: D.red));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _forgotPassword() async {
    try {
      await context.read<AppState>().sendPasswordReset(_emailCtrl.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Password reset email sent.'),
          backgroundColor: D.green));
    } catch (e) {
      if (mounted) {
        final message = e is AuthFailure ? e.message : '$e';
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message), backgroundColor: D.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.app;
    return Scaffold(
      backgroundColor: c.bg,
      body: FadeTransition(
        opacity: _fade,
        child: Stack(
          children: [
            Positioned(
              top: -80,
              left: -30,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: c.yellow.withAlpha(context.isLightApp ? 55 : 28),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              top: 120,
              right: -40,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  color: D.green.withAlpha(context.isLightApp ? 18 : 10),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 40),
                      Center(
                        child: Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: c.yellow,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                  color: c.glow,
                                  blurRadius: 32,
                                  offset: const Offset(0, 12))
                            ],
                          ),
                          child: const Center(child: AppIcon('logo', size: 50)),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Center(
                        child: Column(children: [
                          Text('PennyWise',
                              style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w900,
                                  color: c.textPri,
                                  letterSpacing: -1)),
                          const SizedBox(height: 4),
                          Text(
                            _isLogin
                                ? 'Smart money. Real results.'
                                : 'Create your account and take control of every expense.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: c.textSec, fontSize: 14, height: 1.4),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 28),
                      Container(
                        decoration: BoxDecoration(
                            color: c.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: c.border)),
                        padding: const EdgeInsets.all(4),
                        child: Row(children: [
                          _LTab(
                              label: 'Sign In',
                              active: _isLogin,
                              onTap: () => setState(() => _isLogin = true)),
                          _LTab(
                              label: 'Sign Up',
                              active: !_isLogin,
                              onTap: () => setState(() => _isLogin = false)),
                        ]),
                      ),
                      const SizedBox(height: 24),
                      if (!_isLogin) ...[
                        _LF(
                            ctrl: _nameCtrl,
                            label: 'Full Name',
                            icon: Icons.person_outline),
                        const SizedBox(height: 12)
                      ],
                      _LF(
                          ctrl: _emailCtrl,
                          label: 'Email',
                          icon: Icons.email_outlined,
                          keyboard: TextInputType.emailAddress),
                      const SizedBox(height: 12),
                      _LF(
                        ctrl: _passCtrl,
                        label: 'Password',
                        icon: Icons.lock_outline,
                        obscure: _obscure,
                        suffix: IconButton(
                          icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: c.textMut,
                              size: 20),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      if (_isLogin) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                              onPressed: _loading ? null : _forgotPassword,
                              child: Text('Forgot password?',
                                  style: TextStyle(color: c.yellowDark))),
                        ),
                      ] else ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: c.cardAlt,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: c.border),
                          ),
                          child: Row(children: [
                            const Icon(Icons.verified_user_outlined,
                                color: D.green, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Your monthly spend, balance and goals will start updating right after the first purchase.',
                                style: TextStyle(
                                    color: c.textSec,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ]),
                        ),
                      ],
                      const SizedBox(height: 16),
                      SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: _loading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: c.yellow,
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                              elevation: 0,
                            ),
                            child: _loading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2.5, color: Colors.black))
                                : Text(_isLogin ? 'Sign In' : 'Create Account',
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700)),
                          )),
                      const SizedBox(height: 18),
                      Row(children: [
                        Expanded(child: Divider(color: c.border)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text('or continue with',
                              style: TextStyle(
                                  color: c.textSec,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                        ),
                        Expanded(child: Divider(color: c.border)),
                      ]),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: OutlinedButton(
                          onPressed: _loading ? null : _submitGoogle,
                          style: OutlinedButton.styleFrom(
                              side: BorderSide(color: c.border),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                              backgroundColor: c.card),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(999)),
                                child: const Center(
                                    child: Text('G',
                                        style: TextStyle(
                                            color: Color(0xFF4285F4),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w900))),
                              ),
                              const SizedBox(width: 10),
                              Text('Continue with Google',
                                  style: TextStyle(
                                      color: c.textPri,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LTab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _LTab({required this.label, required this.active, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = context.app;
    return Expanded(
        child: GestureDetector(
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                  color: active ? c.yellow : Colors.transparent,
                  borderRadius: BorderRadius.circular(12)),
              child: Center(
                  child: Text(label,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: active ? Colors.black : c.textSec))),
            )));
  }
}

class _LF extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final IconData icon;
  final TextInputType? keyboard;
  final bool obscure;
  final Widget? suffix;
  const _LF(
      {required this.ctrl,
      required this.label,
      required this.icon,
      this.keyboard,
      this.obscure = false,
      this.suffix});
  @override
  Widget build(BuildContext context) {
    final c = context.app;
    return Container(
      decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.border)),
      child: TextField(
        controller: ctrl,
        keyboardType: keyboard,
        obscureText: obscure,
        style: TextStyle(color: c.textPri),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: c.textSec),
          prefixIcon: Icon(icon, color: c.textSec, size: 20),
          suffixIcon: suffix,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// QUICK ADD SHEET
// ═══════════════════════════════════════════════════════════

class _QuickAddSheet extends StatefulWidget {
  final int initialTab;
  const _QuickAddSheet({this.initialTab = 0});
  @override
  State<_QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<_QuickAddSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  final _amtCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  IncomeSource _incomeSrc = IncomeSource.salary;
  ExpenseCat _expenseCat = ExpenseCat.food;
  bool _uploadingReceipt = false;
  String? _receiptUrl;
  String? _receiptName;

  @override
  void initState() {
    super.initState();
    _tab = TabController(
        length: 2, vsync: this, initialIndex: widget.initialTab.clamp(0, 1));
  }

  @override
  void dispose() {
    _tab.dispose();
    _amtCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _attachReceipt(AppState state) async {
    setState(() => _uploadingReceipt = true);
    try {
      if (kIsWeb) {
        final file = await pickBrowserFile(accept: 'image/*');
        if (file == null) {
          if (mounted) setState(() => _uploadingReceipt = false);
          return;
        }
        final url = await state.uploadUserFile(
          bytes: file.bytes,
          folder: 'receipts',
          fileName: file.name,
          contentType: file.contentType,
        );
        if (!mounted) return;
        setState(() {
          _receiptUrl = url;
          _receiptName = file.name;
          _uploadingReceipt = false;
        });
      } else {
        final picker = ImagePicker();
        final picked = await picker.pickImage(source: ImageSource.gallery);
        if (picked == null) {
          if (mounted) setState(() => _uploadingReceipt = false);
          return;
        }
        final bytes = await picked.readAsBytes();
        final fileName = picked.name;
        final url = await state.uploadUserFile(
          bytes: bytes,
          folder: 'receipts',
          fileName: fileName,
          contentType: null,
        );
        if (!mounted) return;
        setState(() {
          _receiptUrl = url;
          _receiptName = fileName;
          _uploadingReceipt = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _uploadingReceipt = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Receipt upload failed: $e'), backgroundColor: D.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final c = context.app;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
                color: c.border, borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
              color: c.input, borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.all(4),
          child: TabBar(
            controller: _tab,
            indicator: BoxDecoration(
                color: c.card, borderRadius: BorderRadius.circular(10)),
            indicatorSize: TabBarIndicatorSize.tab,
            dividerColor: Colors.transparent,
            labelColor: c.textPri,
            unselectedLabelColor: c.textSec,
            labelStyle: const TextStyle(fontWeight: FontWeight.w700),
            tabs: const [
              Tab(
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                    Icon(Icons.arrow_downward, size: 14, color: D.green),
                    SizedBox(width: 6),
                    Text('Income')
                  ])),
              Tab(
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                    Icon(Icons.arrow_upward, size: 14, color: D.red),
                    SizedBox(width: 6),
                    Text('Expense')
                  ])),
            ],
            onTap: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
              color: c.input,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: _tab.index == 0 ? D.green : D.red, width: 1.5)),
          child: TextField(
            controller: _amtCtrl,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: _tab.index == 0 ? D.green : D.red),
            decoration: InputDecoration(
                hintText: '0.00',
                hintStyle: TextStyle(
                    color: (_tab.index == 0 ? D.green : D.red).withAlpha(80)),
                prefixText: '${s.profile.currency} ',
                prefixStyle: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: c.textSec),
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
              color: c.input,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.border)),
          child: TextField(
            controller: _noteCtrl,
            style: TextStyle(color: c.textPri),
            decoration: InputDecoration(
              hintText: 'Description (optional)',
              hintStyle: TextStyle(color: c.textSec),
              prefixIcon: Icon(Icons.edit_note, color: c.textSec),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
            height: 54,
            child: TabBarView(
                controller: _tab,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  // Income sources
                  ListView(
                      scrollDirection: Axis.horizontal,
                      children: IncomeSource.values.map((src) {
                        final sel = src == _incomeSrc;
                        return GestureDetector(
                            onTap: () => setState(() => _incomeSrc = src),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                  color: sel ? D.green : c.card,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color: sel ? D.green : c.border)),
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AppIcon(_iconType(src.label), size: 18),
                                    const SizedBox(width: 6),
                                    Text(src.label,
                                        style: TextStyle(
                                            color:
                                                sel ? Colors.white : c.textSec,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13)),
                                  ]),
                            ));
                      }).toList()),
                  // Expense cats
                  ListView(
                      scrollDirection: Axis.horizontal,
                      children: ExpenseCat.values
                          .where((cat) => cat.selectable)
                          .map((cat) {
                        final sel = cat == _expenseCat;
                        return GestureDetector(
                            onTap: () => setState(() => _expenseCat = cat),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                  color: sel ? cat.color : c.card,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color: sel ? cat.color : c.border)),
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AppIcon(_iconType(cat.label), size: 18),
                                    const SizedBox(width: 6),
                                    Text(cat.label,
                                        style: TextStyle(
                                            color:
                                                sel ? Colors.white : c.textSec,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13)),
                                  ]),
                            ));
                      }).toList()),
                ])),
        const SizedBox(height: 12),
        if (_tab.index == 1) ...[
          GestureDetector(
            onTap: _uploadingReceipt ? null : () => _attachReceipt(s),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                  color: _receiptUrl != null
                      ? D.green.withAlpha(25)
                      : _uploadingReceipt
                          ? D.blue.withAlpha(18)
                          : c.input,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: _receiptUrl != null
                          ? D.green
                          : _uploadingReceipt
                              ? D.blue
                              : c.border)),
              child: Row(children: [
        Icon(
          _uploadingReceipt
            ? Icons.sync
            : _receiptUrl != null
              ? Icons.check_circle
              : Icons.camera_alt_outlined,
                    color: _uploadingReceipt
                        ? D.blue
                        : _receiptUrl != null
                            ? D.green
                            : c.textSec,
                    size: 18),
                const SizedBox(width: 8),
                Text(
                    _uploadingReceipt
                        ? 'Uploading receipt...'
                        : _receiptUrl != null
                            ? (_receiptName?.isNotEmpty == true
                                ? _receiptName!
                                : 'Receipt attached')
                            : 'Attach receipt photo',
                    style: TextStyle(
                        color: _uploadingReceipt
                            ? D.blue
                            : _receiptUrl != null
                                ? D.green
                                : c.textSec,
                        fontWeight: FontWeight.w600,
                        fontSize: 13)),
                const Spacer(),
                Text('Cloudinary',
                    style: TextStyle(color: c.textMut, fontSize: 10)),
              ]),
            ),
          ),
          const SizedBox(height: 12),
        ],
        SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () async {
                final parsedAmount =
                    double.tryParse(_amtCtrl.text.replaceAll(',', '.'));
                final amount =
                    parsedAmount == null ? null : _money(parsedAmount);
                if (amount == null || amount <= 0) return;
                final s = context.read<AppState>();
                final isIncome = _tab.index == 0;
                final cur = s.profile.currency;

                if (!isIncome) {
                  // Check category limit before adding
                  final catLabel = _expenseCat.label;
                  final limit = s.categoryLimits[catLabel];
                  final currentSpend = s.expensesByCategory[catLabel] ?? 0.0;
                  final projectedSpend = _money(currentSpend + amount);
                  final balanceBefore = s.balance;
                  final balanceAfter = _money(balanceBefore - amount);
                  if (limit != null && limit > 0) {
                    if (projectedSpend > limit) {
                      final proceed = await showDialog<bool>(
                        context: context,
                        builder: (dlg) => AlertDialog(
                          backgroundColor: c.dialog,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                          title: Row(children: [
                            Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                    color:
                                        const Color(0xFFEF4444).withAlpha(25),
                                    borderRadius: BorderRadius.circular(10)),
                                child: const Icon(Icons.warning_amber_rounded,
                                    color: Color(0xFFEF4444), size: 20)),
                            const SizedBox(width: 10),
                            Expanded(
                                child: Text('Budget Limit Exceeded!',
                                    style: TextStyle(
                                        color: c.textPri,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800))),
                          ]),
                          content: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Category: $catLabel',
                                    style: TextStyle(color: c.textSec)),
                                const SizedBox(height: 6),
                                Text('Limit: ${_moneyLabel(cur, limit)}',
                                    style: TextStyle(color: c.textSec)),
                                Text(
                                    'Current spend: ${_moneyLabel(cur, currentSpend)}',
                                    style: TextStyle(color: c.textSec)),
                                const SizedBox(height: 6),
                                Text(
                                    'This expense: ${_moneyLabel(cur, amount)}',
                                    style: const TextStyle(
                                        color: Color(0xFFEF4444),
                                        fontWeight: FontWeight.w700)),
                                const SizedBox(height: 8),
                                Text(
                                    'You will exceed your limit by ${_moneyLabel(cur, projectedSpend - limit)}.',
                                    style: const TextStyle(
                                        color: Color(0xFFEF4444),
                                        fontWeight: FontWeight.w600)),
                              ]),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(dlg, false),
                                child: Text('Cancel',
                                    style: TextStyle(color: c.textSec))),
                            ElevatedButton(
                                onPressed: () => Navigator.pop(dlg, true),
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFEF4444),
                                    foregroundColor: Colors.white),
                                child: const Text('Add Anyway')),
                          ],
                        ),
                      );
                      if (proceed != true) return;
                      // Show limit warning notification
                      if (mounted)
                        NotificationService.showLimitWarning(
                            context, catLabel, projectedSpend, limit, cur);
                    }
                  }
                  await s.addTx(MoneyTx.expense(
                      amount: amount,
                      cat: _expenseCat,
                      note: _noteCtrl.text.trim(),
                      receipt: _receiptUrl));
                  if (mounted) {
                    NotificationService.showExpenseNotification(
                        context, _expenseCat.label, amount, cur);
                    if (limit != null &&
                        currentSpend < limit * 0.9 &&
                        projectedSpend >= limit * 0.9 &&
                        projectedSpend <= limit) {
                      NotificationService.showBudgetThreshold(
                          context, catLabel, projectedSpend, limit, cur);
                    }
                    if (balanceBefore >= 10000 && balanceAfter < 10000) {
                      NotificationService.showLowBalance(
                          context, balanceAfter, cur);
                    }
                  }
                } else {
                  await s.addTx(MoneyTx.income(
                      amount: amount,
                      source: _incomeSrc,
                      note: _noteCtrl.text.trim()));
                }
                if (mounted) Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: _tab.index == 0 ? D.green : D.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0),
              child: Text(_tab.index == 0 ? 'Add Income' : 'Add Expense',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700)),
            )),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// HOME SCREEN
// ═══════════════════════════════════════════════════════════

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      Consumer<AppState>(builder: (ctx, s, _) {
        final cur = s.profile.currency;
        final txs = s.thisMonthTxs.reversed.toList();
        final notificationCount = s.notifications.length;
        final c = context.app;

        return Scaffold(
          backgroundColor: c.bg,
          body: CustomScrollView(slivers: [
            // App bar
            SliverToBoxAdapter(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 56, 20, 0),
              child: Row(children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Hello, ${s.profile.name}',
                      style: TextStyle(color: c.textSec, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text('Your money at a glance',
                      style: TextStyle(
                          color: c.textPri,
                          fontSize: 18,
                          fontWeight: FontWeight.w800)),
                ]),
                const Spacer(),
                _IconBtn(
                    icon: Icons.notifications_outlined,
                    badgeCount: notificationCount,
                    onTap: () => _openNotificationCenter(context)),
              ]),
            )),

            // Balance card
            SliverToBoxAdapter(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: _BalanceCard(s: s),
            )),

            // Income / Expense row — tappable
            SliverToBoxAdapter(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(children: [
                Expanded(
                    child: _MiniStatCard(
                  label: 'Total Income',
                  amount: s.totalIncome,
                  cur: cur,
                  color: D.green,
                  icon: Icons.arrow_downward,
                  onTap: () => _showBreakdown(context, s, isIncome: true),
                )),
                const SizedBox(width: 12),
                Expanded(
                    child: _MiniStatCard(
                  label: 'Total Expenses',
                  amount: s.totalExpenses,
                  cur: cur,
                  color: D.red,
                  icon: Icons.arrow_upward,
                  onTap: () => _showBreakdown(context, s, isIncome: false),
                )),
              ]),
            )),

            // Add Transaction button
            SliverToBoxAdapter(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: GestureDetector(
                onTap: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: c.dialog,
                  shape: const RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(28))),
                  builder: (_) => const _QuickAddSheet(),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: D.yellow,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add, color: Colors.black, size: 20),
                        const SizedBox(width: 8),
                        const Text('Add Transaction',
                            style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w800,
                                fontSize: 15)),
                      ]),
                ),
              ),
            )),

            // Transactions header
            SliverToBoxAdapter(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
              child: Text('Transactions',
                  style: TextStyle(
                      color: c.textPri,
                      fontSize: 16,
                      fontWeight: FontWeight.w800)),
            )),

            // Transaction list
            if (txs.isEmpty)
              SliverToBoxAdapter(
                  child: Center(
                      child: Padding(
                          padding: const EdgeInsets.only(top: 40),
                          child: Column(children: [
                            AppIcon('salary', size: 56),
                            const SizedBox(height: 12),
                            Text('No transactions yet',
                                style: TextStyle(color: c.textSec)),
                            const SizedBox(height: 4),
                            Text('Tap Add Transaction to get started',
                                style:
                                    TextStyle(color: c.textMut, fontSize: 12)),
                          ]))))
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                  (_, i) => _TxRow(tx: txs[i], state: s),
                  childCount: txs.length,
                )),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 110)),
          ]),
        );
      });

  void _showBreakdown(BuildContext context, AppState s,
      {required bool isIncome}) {
    final cur = s.profile.currency;
    final map = isIncome ? s.incomeBySource : s.expensesByCategory;
    final total = isIncome ? s.totalIncome : s.totalExpenses;
    final sorted = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final c = context.app;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.dialog,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (_, scrollCtrl) => Column(children: [
          const SizedBox(height: 12),
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: c.border, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(children: [
                Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                        color: (isIncome ? D.green : D.red).withAlpha(25),
                        borderRadius: BorderRadius.circular(10)),
                    child: Icon(
                        isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                        color: isIncome ? D.green : D.red,
                        size: 18)),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(isIncome ? 'Income Breakdown' : 'Expense Breakdown',
                          style: TextStyle(
                              color: c.textPri,
                              fontWeight: FontWeight.w800,
                              fontSize: 18)),
                      Text('$cur ${_fmt(total)} total',
                          style: TextStyle(color: c.textSec, fontSize: 12)),
                    ])),
                // Add button
                GestureDetector(
                  onTap: () {
                    Navigator.pop(ctx);
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: c.dialog,
                      shape: const RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(28))),
                      builder: (_) =>
                          _QuickAddSheet(initialTab: isIncome ? 0 : 1),
                    );
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                        color: isIncome ? D.green : D.red,
                        borderRadius: BorderRadius.circular(10)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.add, color: Colors.white, size: 15),
                      const SizedBox(width: 4),
                      Text('Add',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12)),
                    ]),
                  ),
                ),
              ])),
          const SizedBox(height: 16),
          Expanded(
              child: ListView(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                if (sorted.isEmpty)
                  Center(
                      child: Padding(
                          padding: const EdgeInsets.only(top: 40),
                          child: Text('No data this month',
                              style: TextStyle(color: c.textSec))))
                else
                  ...sorted.map((e) {
                    final color = isIncome
                        ? D.green
                        : (ExpenseCat.values
                            .firstWhere((c) => c.label == e.key,
                                orElse: () => ExpenseCat.other)
                            .color);
                    final pct = total > 0 ? (e.value / total * 100) : 0.0;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: c.border)),
                      child: Row(children: [
                        Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                                color: color.withAlpha(25),
                                borderRadius: BorderRadius.circular(12)),
                            child: Center(
                                child: AppIcon(_iconType(e.key), size: 22))),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(e.key,
                                  style: TextStyle(
                                      color: c.textPri,
                                      fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              ClipRRect(
                                  borderRadius: BorderRadius.circular(3),
                                  child: LinearProgressIndicator(
                                      value: pct / 100,
                                      backgroundColor: color.withAlpha(20),
                                      valueColor:
                                          AlwaysStoppedAnimation<Color>(color),
                                      minHeight: 4)),
                            ])),
                        const SizedBox(width: 12),
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                  '${isIncome ? "+" : "-"}$cur ${_fmt(e.value)}',
                                  style: TextStyle(
                                      color: color,
                                      fontWeight: FontWeight.w800)),
                              Text('${pct.toStringAsFixed(1)}%',
                                  style: TextStyle(
                                      color: c.textSec, fontSize: 11)),
                            ]),
                      ]),
                    );
                  }),
                const SizedBox(height: 40),
              ])),
        ]),
      ),
    );
  }

  void _openNotificationCenter(BuildContext context) {
    final c = context.app;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.dialog,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => const _NotificationCenterSheet(),
    );
  }
}

class _NotificationCenterSheet extends StatelessWidget {
  const _NotificationCenterSheet();

  @override
  Widget build(BuildContext context) {
    final c = context.app;
    return Consumer<AppState>(
      builder: (ctx, s, _) => DraggableScrollableSheet(
        initialChildSize: 0.62,
        maxChildSize: 0.92,
        minChildSize: 0.36,
        expand: false,
        builder: (_, scrollCtrl) => Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: c.border, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: D.yellow.withAlpha(28),
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.notifications_active_rounded,
                        color: D.yellow, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Notifications',
                            style: TextStyle(
                                color: c.textPri,
                                fontWeight: FontWeight.w800,
                                fontSize: 18)),
                        Text(
                            s.notifications.isEmpty
                                ? 'No alerts yet'
                                : '${s.notifications.length} saved alerts',
                            style: TextStyle(color: c.textSec, fontSize: 12)),
                      ],
                    ),
                  ),
                  if (s.notifications.isNotEmpty)
                    TextButton(
                        onPressed: () => s.clearNotifications(),
                        child: const Text('Clear all')),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: s.notifications.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 84,
                              height: 84,
                              decoration: BoxDecoration(
                                  color: c.surface,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(color: c.border)),
                              child: const Center(
                                  child: AppIcon('logo', size: 42)),
                            ),
                            const SizedBox(height: 16),
                            Text('No notifications yet',
                                style: TextStyle(
                                    color: c.textPri,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16)),
                            const SizedBox(height: 6),
                            Text(
                                'Your budget warnings, low-balance alerts, and goal updates will appear here.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: c.textSec,
                                    height: 1.45,
                                    fontSize: 13)),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      controller: scrollCtrl,
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                      itemCount: s.notifications.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final item = s.notifications[i];
                        final visual = _notificationVisual(item.kind);
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                              color: c.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: c.border)),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                    color: visual.color.withAlpha(24),
                                    borderRadius: BorderRadius.circular(12)),
                                child: Icon(visual.icon,
                                    color: visual.color, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.title,
                                        style: TextStyle(
                                            color: c.textPri,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14)),
                                    const SizedBox(height: 4),
                                    Text(item.body,
                                        style: TextStyle(
                                            color: c.textSec,
                                            height: 1.42,
                                            fontSize: 12.5)),
                                    const SizedBox(height: 8),
                                    Text(
                                        DateFormat('MMM d, yyyy • HH:mm')
                                            .format(item.createdAt),
                                        style: TextStyle(
                                            color: c.textMut, fontSize: 11)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final AppState s;
  const _BalanceCard({required this.s});

  @override
  Widget build(BuildContext context) {
    final bal = s.balance;
    final cur = s.profile.currency;
    final isPositive = bal >= 0;
    final c = context.app;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: c.yellow,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: c.glow.withAlpha(120),
              blurRadius: 30,
              offset: const Offset(0, 10))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
        const Text('Total Balance',
            style: TextStyle(
                color: Colors.black54,
                fontSize: 14,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text(_signedMoney(cur, bal),
            style: const TextStyle(
                color: Colors.black,
                fontSize: 38,
                fontWeight: FontWeight.w900,
                letterSpacing: -1)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
              color: Colors.black.withAlpha(15),
              borderRadius: BorderRadius.circular(20)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(isPositive ? Icons.trending_up : Icons.trending_down,
                size: 14, color: isPositive ? Colors.black87 : D.red),
            const SizedBox(width: 4),
            Text(
                isPositive
                    ? 'Balance after expenses'
                    : 'Overspending this month',
                style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ]),
        ),
        const SizedBox(height: 14),
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _BalChip(
              label: 'Income',
              amount: s.totalIncome,
              cur: cur,
              color: D.green,
              icon: Icons.arrow_downward),
          Container(width: 1, height: 36, color: Colors.black.withAlpha(20)),
          _BalChip(
              label: 'Expenses',
              amount: s.totalExpenses,
              cur: cur,
              color: D.red,
              icon: Icons.arrow_upward,
              sign: '-'),
        ]),
      ]),
    );
  }
}

class _BalChip extends StatelessWidget {
  final String label, cur;
  final double amount;
  final Color color;
  final IconData icon;
  final String sign;
  const _BalChip(
      {required this.label,
      required this.amount,
      required this.cur,
      required this.color,
      required this.icon,
      this.sign = '+'});
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white, size: 16)),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$sign$cur ${_fmt(amount)}',
              style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w800,
                  fontSize: 16)),
          Text(label,
              style: const TextStyle(color: Colors.black54, fontSize: 11)),
        ]),
      ]);
}

class _MiniStatCard extends StatelessWidget {
  final String label, cur;
  final double amount;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;
  const _MiniStatCard(
      {required this.label,
      required this.amount,
      required this.cur,
      required this.color,
      required this.icon,
      this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = context.app;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: c.border)),
        child: Row(children: [
          Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  color: color.withAlpha(30),
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 18)),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(label, style: TextStyle(color: c.textSec, fontSize: 11)),
                const SizedBox(height: 2),
                Text('$cur ${_fmt(amount)}',
                    style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w800,
                        fontSize: 15)),
                if (onTap != null)
                  Text('tap to see →',
                      style: TextStyle(color: c.textMut, fontSize: 9)),
              ])),
        ]),
      ),
    );
  }
}

class _TxRow extends StatelessWidget {
  final MoneyTx tx;
  final AppState state;
  const _TxRow({required this.tx, required this.state});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('MMM d · HH:mm');
    final c = context.app;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.border)),
      child: Row(children: [
        Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: tx.categoryColor.withAlpha(30),
                borderRadius: BorderRadius.circular(13)),
            child:
                Center(child: AppIcon(_iconType(tx.categoryLabel), size: 24))),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tx.note,
              style: TextStyle(
                  color: c.textPri, fontWeight: FontWeight.w700, fontSize: 14)),
          const SizedBox(height: 2),
          Row(children: [
            Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                    color: tx.categoryColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(6)),
                child: Text(tx.categoryLabel,
                    style: TextStyle(
                        color: tx.categoryColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w700))),
            const SizedBox(width: 6),
            Text(fmt.format(tx.date),
                style: TextStyle(color: c.textMut, fontSize: 11)),
          ]),
          if (tx.receiptPath != null) ...[
            const SizedBox(height: 2),
            GestureDetector(
              onTap: () => showDialog(
                  context: context,
                  builder: (dlg) => Dialog(
                        backgroundColor: c.dialog,
                        insetPadding: const EdgeInsets.all(20),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: double.infinity,
                                color: c.card,
                                padding: const EdgeInsets.all(12),
                                child: Text('Receipt preview',
                                    style: TextStyle(
                                        color: c.textPri,
                                        fontWeight: FontWeight.w700)),
                              ),
                              Image.network(tx.receiptPath!,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => Padding(
                                        padding: const EdgeInsets.all(24),
                                        child: Text('Unable to load receipt.',
                                            style: TextStyle(color: c.textSec)),
                                      )),
                            ],
                          ),
                        ),
                      )),
              child: const Row(children: [
                Icon(Icons.attach_file, size: 10, color: D.teal),
                SizedBox(width: 2),
                Text('view receipt',
                    style: TextStyle(
                        color: D.teal,
                        fontSize: 10,
                        fontWeight: FontWeight.w600))
              ]),
            )
          ],
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(
              '${tx.isIncome ? '+' : '-'}${state.profile.currency} ${_fmt(tx.amount)}',
              style: TextStyle(
                  color: tx.isIncome ? D.green : D.red,
                  fontWeight: FontWeight.w800,
                  fontSize: 15)),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => showDialog(
                context: context,
                builder: (dlg) => AlertDialog(
                      backgroundColor: c.dialog,
                      title: Text('Delete?',
                          style: TextStyle(
                              fontWeight: FontWeight.w800, color: c.textPri)),
                      content: Text(tx.note),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(dlg),
                            child: const Text('Cancel')),
                        ElevatedButton(
                            onPressed: () {
                              state.deleteTx(tx.id);
                              Navigator.pop(dlg);
                            },
                            style: ElevatedButton.styleFrom(
                                backgroundColor: D.red,
                                foregroundColor: Colors.white),
                            child: const Text('Delete')),
                      ],
                    )),
            child: Text('delete',
                style: TextStyle(color: c.textMut, fontSize: 11)),
          ),
        ]),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// STATS SCREEN
// ═══════════════════════════════════════════════════════════

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});
  @override
  State<StatsScreen> createState() => _StatsState();
}

class _StatsState extends State<StatsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this);
  String _selectedRange = '6M';
  DateTime _selectedStatsDate = DateTime.now();

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Consumer<AppState>(builder: (ctx, s, _) {
        final c = context.app;
        return Scaffold(
          backgroundColor: c.bg,
          appBar: AppBar(
            title: const Text('Statistics'),
            backgroundColor: c.bg,
            bottom: PreferredSize(
                preferredSize: const Size.fromHeight(52),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Container(
                    decoration: BoxDecoration(
                        color: c.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: c.border)),
                    padding: const EdgeInsets.all(4),
                    child: TabBar(
                      controller: _tab,
                      indicator: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(10)),
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      labelColor: c.textPri,
                      unselectedLabelColor: c.textSec,
                      labelStyle: const TextStyle(fontWeight: FontWeight.w700),
                      tabs: const [
                        Tab(text: 'Categories'),
                        Tab(text: 'Monthly Spending')
                      ],
                      onTap: (_) => setState(() {}),
                    ),
                  ),
                )),
          ),
          body: TabBarView(controller: _tab, children: [
            _CategoriesTab(s: s),
            _MonthlyTab(
                s: s,
                selectedDate: _selectedStatsDate,
                selectedRange: _selectedRange,
                onRangeChanged: (r) => setState(() => _selectedRange = r),
                onDateChanged: (date) =>
                    setState(() => _selectedStatsDate = date)),
          ]),
        );
      });
}

class _CategoriesTab extends StatefulWidget {
  final AppState s;
  const _CategoriesTab({required this.s});
  @override
  State<_CategoriesTab> createState() => _CategoriesTabState();
}

class _CategoriesTabState extends State<_CategoriesTab> {
  String? _selectedCat;

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final cur = s.profile.currency;
    final total = s.totalExpenses;
    final bycat = s.expensesByCategory;
    final sorted = bycat.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final c = context.app;

    final colorMap = <String, Color>{};
    for (final cat in ExpenseCat.values) {
      colorMap[cat.label] = cat.color;
    }

    // If a category is selected, show its transactions
    if (_selectedCat != null) {
      final catTxs = s.thisMonthTxs
          .where((t) => t.isExpense && t.categoryLabel == _selectedCat)
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      final catColor = colorMap[_selectedCat!] ?? c.textSec;
      final catTotal = bycat[_selectedCat!] ?? 0;
      final limit = s.categoryLimits[_selectedCat!];

      return Column(children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          color: c.bg,
          child: Row(children: [
            GestureDetector(
              onTap: () => setState(() => _selectedCat = null),
              child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: c.border)),
                  child: Icon(Icons.arrow_back_ios_new,
                      size: 14, color: c.textSec)),
            ),
            const SizedBox(width: 12),
            Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    color: catColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(10)),
                child:
                    Center(child: AppIcon(_iconType(_selectedCat!), size: 20))),
            const SizedBox(width: 10),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(_selectedCat!,
                      style: TextStyle(
                          color: c.textPri,
                          fontWeight: FontWeight.w800,
                          fontSize: 16)),
                  Text('$cur ${_fmt(catTotal)} this month',
                      style: TextStyle(color: catColor, fontSize: 12)),
                ])),
            if (limit != null)
              Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color: catTotal > limit
                          ? D.red.withAlpha(25)
                          : D.green.withAlpha(25),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text('Limit: $cur ${_fmt(limit)}',
                      style: TextStyle(
                          color: catTotal > limit ? D.red : D.green,
                          fontSize: 11,
                          fontWeight: FontWeight.w700))),
          ]),
        ),
        if (limit != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                    value: (catTotal / limit).clamp(0, 1),
                    backgroundColor: catColor.withAlpha(20),
                    valueColor: AlwaysStoppedAnimation<Color>(
                        catTotal > limit ? D.red : catColor),
                    minHeight: 6)),
          ),
        const SizedBox(height: 8),
        Expanded(
            child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
              if (catTxs.isEmpty)
                Center(
                    child: Padding(
                        padding: const EdgeInsets.only(top: 40),
                        child: Text('No transactions in this category',
                            style: TextStyle(color: c.textSec))))
              else
                ...catTxs.map((tx) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          color: c.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: c.border)),
                      child: Row(children: [
                        Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                                color: catColor.withAlpha(25),
                                borderRadius: BorderRadius.circular(12)),
                            child: Center(
                                child: AppIcon(_iconType(tx.categoryLabel),
                                    size: 22))),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(tx.note,
                                  style: TextStyle(
                                      color: c.textPri,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14)),
                              Text(DateFormat('MMM d · HH:mm').format(tx.date),
                                  style: TextStyle(
                                      color: c.textMut, fontSize: 11)),
                            ])),
                        Text('-$cur ${_fmt(tx.amount)}',
                            style: TextStyle(
                                color: catColor, fontWeight: FontWeight.w800)),
                      ]),
                    )),
              const SizedBox(height: 40),
            ])),
      ]);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(
            child: SizedBox(
                height: 220,
                width: 220,
                child: _DonutChart(
                    data: sorted, colorMap: colorMap, total: total, cur: cur))),
        const SizedBox(height: 24),
        Text('${DateFormat('MMMM yyyy').format(DateTime.now())} Breakdown',
            style: TextStyle(
                color: c.textSec, fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 6),
        Text('Tap a category to see details',
            style: TextStyle(color: c.textMut, fontSize: 11)),
        const SizedBox(height: 12),
        if (sorted.isEmpty)
          Center(
              child: Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Text('No expenses this month',
                      style: TextStyle(color: c.textSec))))
        else
          Wrap(
              spacing: 10,
              runSpacing: 10,
              children: sorted.map((e) {
                final color = colorMap[e.key] ?? c.textSec;
                final pct = total > 0 ? (e.value / total * 100) : 0.0;
                final txCount = s.thisMonthTxs
                    .where((t) => t.isExpense && t.categoryLabel == e.key)
                    .length;
                final limit = s.categoryLimits[e.key];
                final overLimit = limit != null && e.value > limit;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCat = e.key),
                  child: SizedBox(
                      width: (MediaQuery.of(context).size.width - 50) / 2,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                            color: c.card,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                                color: overLimit ? D.red : c.border,
                                width: overLimit ? 1.5 : 1)),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                        color: color.withAlpha(25),
                                        borderRadius: BorderRadius.circular(9)),
                                    child: Center(
                                        child: AppIcon(_iconType(e.key),
                                            size: 18))),
                                const SizedBox(width: 8),
                                Expanded(
                                    child: Text(e.key,
                                        style: TextStyle(
                                            color: c.textPri,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13),
                                        overflow: TextOverflow.ellipsis)),
                                if (overLimit)
                                  const Icon(Icons.warning_rounded,
                                      color: D.red, size: 14),
                              ]),
                              const SizedBox(height: 6),
                              Text('$txCount Transactions',
                                  style: TextStyle(
                                      color: c.textSec, fontSize: 11)),
                              const SizedBox(height: 4),
                              Text('-$cur ${_fmt(e.value)}',
                                  style: TextStyle(
                                      color: color,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15)),
                              if (limit != null)
                                Text('Limit: $cur ${_fmt(limit)}',
                                    style: TextStyle(
                                        color: overLimit ? D.red : c.textMut,
                                        fontSize: 10)),
                              const SizedBox(height: 6),
                              Text('${pct.toStringAsFixed(1)}%',
                                  style: TextStyle(
                                      color: c.textMut, fontSize: 11)),
                              const SizedBox(height: 6),
                              ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                      value: limit != null
                                          ? (e.value / limit).clamp(0, 1)
                                          : pct / 100,
                                      backgroundColor: color.withAlpha(25),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          overLimit ? D.red : color),
                                      minHeight: 5)),
                              const SizedBox(height: 10),
                              GestureDetector(
                                onTap: () => _showSetLimit(context, e.key, s),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 10),
                                  decoration: BoxDecoration(
                                      color: c.surface,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: c.border)),
                                  child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.tune_rounded,
                                            size: 14, color: c.textSec),
                                        const SizedBox(width: 6),
                                        Text('Set category limit',
                                            style: TextStyle(
                                                color: c.textSec,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700)),
                                      ]),
                                ),
                              ),
                            ]),
                      )),
                );
              }).toList()),
        const SizedBox(height: 80),
      ]),
    );
  }

  void _showSetLimit(BuildContext context, String catLabel, AppState s) {
    final existing = s.categoryLimits[catLabel];
    final suggested = s.suggestedLimitForCategory(catLabel);
    final ctrl =
        TextEditingController(text: existing?.toStringAsFixed(0) ?? '');
    final cur = s.profile.currency;
    final catColor = ExpenseCat.values
        .firstWhere((c) => c.label == catLabel, orElse: () => ExpenseCat.other)
        .color;
    final palette = context.app;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.dialog,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Center(
              child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: palette.border,
                      borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 16),
          Row(children: [
            Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    color: catColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(10)),
                child: Center(child: AppIcon(_iconType(catLabel), size: 20))),
            const SizedBox(width: 10),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text('Limit for $catLabel',
                      style: TextStyle(
                          color: palette.textPri,
                          fontSize: 18,
                          fontWeight: FontWeight.w800)),
                  Text('Suggested: $cur ${_fmt(suggested)}',
                      style: TextStyle(color: palette.textSec, fontSize: 12)),
                ])),
          ]),
          const SizedBox(height: 16),
          // Suggested limit button
          GestureDetector(
            onTap: () => ctrl.text = suggested.toStringAsFixed(0),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: D.teal.withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: D.teal.withAlpha(60))),
              child: Row(children: [
                const Icon(Icons.auto_awesome, color: D.teal, size: 16),
                const SizedBox(width: 8),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      const Text('AI Suggested Limit',
                          style: TextStyle(
                              color: D.teal,
                              fontWeight: FontWeight.w700,
                              fontSize: 12)),
                      Text(
                          'Based on your income & spending: $cur ${_fmt(suggested)}',
                          style:
                              TextStyle(color: palette.textSec, fontSize: 11)),
                    ])),
                Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                        color: D.teal, borderRadius: BorderRadius.circular(6)),
                    child: const Text('Use',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 11))),
              ]),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
                color: palette.input,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: catColor, width: 1.5)),
            child: TextField(
                controller: ctrl,
                autofocus: true,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: TextStyle(
                    fontSize: 26, fontWeight: FontWeight.w900, color: catColor),
                decoration: InputDecoration(
                    hintText: '0',
                    hintStyle: TextStyle(color: catColor.withAlpha(60)),
                    prefixText: '$cur ',
                    prefixStyle: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: palette.textSec),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12))),
          ),
          const SizedBox(height: 16),
          Row(children: [
            if (existing != null)
              Expanded(
                  child: OutlinedButton(
                onPressed: () async {
                  await s.removeCategoryLimit(catLabel);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                style: OutlinedButton.styleFrom(
                    foregroundColor: D.red,
                    side: const BorderSide(color: D.red),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                child: const Text('Remove',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              )),
            if (existing != null) const SizedBox(width: 10),
            Expanded(
                child: ElevatedButton(
              onPressed: () async {
                final val = double.tryParse(ctrl.text.replaceAll(',', '.'));
                if (val == null || val <= 0) return;
                await s.setCategoryLimit(catLabel, val);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: catColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0),
              child: const Text('Save Limit',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            )),
          ]),
        ]),
      ),
    );
  }
}

class _DonutChart extends StatelessWidget {
  final List<MapEntry<String, double>> data;
  final Map<String, Color> colorMap;
  final double total;
  final String cur;
  const _DonutChart(
      {required this.data,
      required this.colorMap,
      required this.total,
      required this.cur});

  @override
  Widget build(BuildContext context) {
    final c = context.app;
    return CustomPaint(
      painter: _DonutPainter(
          data: data,
          colorMap: colorMap,
          total: total,
          emptyColor: c.border,
          fallbackColor: c.textSec),
      child: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.wallet, color: c.textSec, size: 28),
        const SizedBox(height: 6),
        Text('$cur ${_fmt(total)}',
            style: TextStyle(
                color: c.textPri, fontSize: 20, fontWeight: FontWeight.w900)),
        Text(DateFormat('MMMM yyyy').format(DateTime.now()),
            style: TextStyle(color: c.textSec, fontSize: 11)),
      ])),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<MapEntry<String, double>> data;
  final Map<String, Color> colorMap;
  final double total;
  final Color emptyColor;
  final Color fallbackColor;
  const _DonutPainter(
      {required this.data,
      required this.colorMap,
      required this.total,
      required this.emptyColor,
      required this.fallbackColor});

  @override
  void paint(Canvas canvas, Size size) {
    if (total == 0 || data.isEmpty) {
      final bg = Paint()
        ..color = emptyColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22;
      canvas.drawCircle(size.center(Offset.zero), size.width / 2 - 12, bg);
      return;
    }
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 12;
    double startAngle = -math.pi / 2;
    for (final e in data) {
      final sweep = (e.value / total) * 2 * math.pi;
      final color = colorMap[e.key] ?? fallbackColor;
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius),
          startAngle, sweep - 0.04, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => true;
}

class _MonthlyTab extends StatelessWidget {
  final AppState s;
  final DateTime selectedDate;
  final String selectedRange;
  final ValueChanged<String> onRangeChanged;
  final ValueChanged<DateTime> onDateChanged;
  const _MonthlyTab(
      {required this.s,
      required this.selectedDate,
      required this.selectedRange,
      required this.onRangeChanged,
      required this.onDateChanged});

  DateTime get _monthAnchor => DateTime(selectedDate.year, selectedDate.month);
  DateTime get _dayAnchor =>
      DateTime(selectedDate.year, selectedDate.month, selectedDate.day);

  List<MoneyTx> _txsForMonth(DateTime month) {
    return s.txs
        .where((t) => t.date.year == month.year && t.date.month == month.month)
        .toList();
  }

  List<Map<String, dynamic>> _monthDailyHistory() {
    final result = <Map<String, dynamic>>[];
    final daysInMonth =
        DateTime(selectedDate.year, selectedDate.month + 1, 0).day;

    for (int i = 1; i <= daysInMonth; i++) {
      final day = DateTime(selectedDate.year, selectedDate.month, i);
      final txs = s.txs
          .where((t) =>
              t.date.year == day.year &&
              t.date.month == day.month &&
              t.date.day == day.day)
          .toList();
      result.add({
        'label': '$i',
        'income': _sumMoney(txs.where((t) => t.isIncome).map((t) => t.amount)),
        'expense':
            _sumMoney(txs.where((t) => t.isExpense).map((t) => t.amount)),
      });
    }

    return result;
  }

  List<Map<String, dynamic>> _dailyHistoryFromSelectedDate() {
    final result = <Map<String, dynamic>>[];
    for (int i = 6; i >= 0; i--) {
      final day = _dayAnchor.subtract(Duration(days: i));
      final txs = s.txs
          .where((t) =>
              t.date.year == day.year &&
              t.date.month == day.month &&
              t.date.day == day.day)
          .toList();
      result.add({
        'label': DateFormat('d MMM').format(day),
        'income': _sumMoney(txs.where((t) => t.isIncome).map((t) => t.amount)),
        'expense':
            _sumMoney(txs.where((t) => t.isExpense).map((t) => t.amount)),
      });
    }
    return result;
  }

  List<Map<String, dynamic>> _monthlyHistoryFromSelectedDate(int months) {
    final result = <Map<String, dynamic>>[];
    for (int i = months - 1; i >= 0; i--) {
      final month = DateTime(_monthAnchor.year, _monthAnchor.month - i);
      final txs = _txsForMonth(month);
      result.add({
        'label': months >= 12
            ? DateFormat('MMM yy').format(month)
            : DateFormat('MMM').format(month),
        'income': _sumMoney(txs.where((t) => t.isIncome).map((t) => t.amount)),
        'expense':
            _sumMoney(txs.where((t) => t.isExpense).map((t) => t.amount)),
      });
    }
    return result;
  }

  List<Map<String, dynamic>> _getHistoryForRange() {
    switch (selectedRange) {
      case '7D':
        return _dailyHistoryFromSelectedDate();
      case '1M':
        return _monthDailyHistory();
      case '3M':
        return _monthlyHistoryFromSelectedDate(3);
      case '6M':
        return _monthlyHistoryFromSelectedDate(6);
      case '1Y':
        return _monthlyHistoryFromSelectedDate(12);
      default:
        return _monthlyHistoryFromSelectedDate(6);
    }
  }

  double _sumHistory(List<Map<String, dynamic>> hist, String key) {
    return _sumMoney(hist.map((item) => item[key] as double));
  }

  String _selectedPeriodLabel() {
    switch (selectedRange) {
      case '7D':
        return '${DateFormat('d MMM y').format(_dayAnchor.subtract(const Duration(days: 6)))} - ${DateFormat('d MMM y').format(_dayAnchor)}';
      case '1M':
        return DateFormat('MMMM y').format(_monthAnchor);
      case '3M':
        final start = DateTime(_monthAnchor.year, _monthAnchor.month - 2);
        return '${DateFormat('MMM y').format(start)} - ${DateFormat('MMM y').format(_monthAnchor)}';
      case '6M':
        final start = DateTime(_monthAnchor.year, _monthAnchor.month - 5);
        return '${DateFormat('MMM y').format(start)} - ${DateFormat('MMM y').format(_monthAnchor)}';
      case '1Y':
        final start = DateTime(_monthAnchor.year, _monthAnchor.month - 11);
        return '${DateFormat('MMM y').format(start)} - ${DateFormat('MMM y').format(_monthAnchor)}';
      default:
        return DateFormat('MMMM y').format(_monthAnchor);
    }
  }

  String _summaryTitle() {
    switch (selectedRange) {
      case '7D':
        return 'Spent in last 7 days';
      case '1M':
        return 'Spent in ${DateFormat('MMMM y').format(_monthAnchor)}';
      case '3M':
        return 'Spent in last 3 months';
      case '6M':
        return 'Spent in last 6 months';
      case '1Y':
        return 'Spent in last 12 months';
      default:
        return 'Period spending';
    }
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035, 12, 31),
      helpText: 'Select a date for statistics',
      cancelText: 'Cancel',
      confirmText: 'Select',
    );

    if (picked != null) {
      onDateChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cur = s.profile.currency;
    final hist = _getHistoryForRange();
    final periodExpense = _sumHistory(hist, 'expense');
    final periodIncome = _sumHistory(hist, 'income');
    final periodNet = periodIncome - periodExpense;
    final maxVal = hist.fold(
        0.0,
        (m, h) => math.max(
            m, math.max(h['income'] as double, h['expense'] as double)));
    final c = context.app;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Time range pills
        SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['7D', '1M', '3M', '6M', '1Y'].map((l) {
                final sel = l == selectedRange;
                return GestureDetector(
                  onTap: () => onRangeChanged(l),
                  child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                          color: sel ? c.yellow : c.card,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: sel ? c.yellow : c.border)),
                      child: Text(l,
                          style: TextStyle(
                              color: sel ? Colors.black : c.textSec,
                              fontWeight: FontWeight.w700,
                              fontSize: 13))),
                );
              }).toList(),
            )),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: () => _pickDate(context),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.border)),
            child: Row(children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                    color: c.yellow.withAlpha(30),
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.calendar_month_outlined,
                    color: c.yellowDark, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('Calendar',
                        style: TextStyle(
                            color: c.textSec,
                            fontSize: 12,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(_selectedPeriodLabel(),
                        style: TextStyle(
                            color: c.textPri,
                            fontSize: 15,
                            fontWeight: FontWeight.w800)),
                  ])),
              Text('Change',
                  style: TextStyle(
                      color: c.yellowDark,
                      fontSize: 12,
                      fontWeight: FontWeight.w800)),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        // Summary
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: c.border)),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_summaryTitle(),
                style: TextStyle(color: c.textSec, fontSize: 13)),
            const SizedBox(height: 6),
            Text('$cur ${_fmt(periodExpense)}',
                style: TextStyle(
                    color: c.textPri,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5)),
            const SizedBox(height: 4),
            Text(_selectedPeriodLabel(),
                style: TextStyle(color: c.textMut, fontSize: 11)),
            const SizedBox(height: 4),
            Row(children: [
              const Icon(Icons.trending_up, color: D.green, size: 14),
              const SizedBox(width: 4),
              Text('$cur ${_fmt(periodNet)} net result',
                  style: const TextStyle(
                      color: D.green,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              _Dot(color: D.blue),
              const SizedBox(width: 4),
              Text('Income', style: TextStyle(color: c.textSec, fontSize: 12)),
              const SizedBox(width: 16),
              _Dot(color: D.red),
              const SizedBox(width: 4),
              Text('Expense', style: TextStyle(color: c.textSec, fontSize: 12)),
            ]),
          ]),
        ),
        const SizedBox(height: 16),
        // Bar chart
        Container(
          height: 200,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: c.border)),
          child: _BarChart(hist: hist, maxVal: maxVal),
        ),
        const SizedBox(height: 80),
      ]),
    );
  }
}

class _Dot extends StatelessWidget {
  final Color color;
  const _Dot({required this.color});
  @override
  Widget build(BuildContext context) => Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

class _BarChart extends StatelessWidget {
  final List<Map<String, dynamic>> hist;
  final double maxVal;
  const _BarChart({required this.hist, required this.maxVal});

  @override
  Widget build(BuildContext context) {
    final c = context.app;
    if (maxVal == 0)
      return Center(
          child: Text('No data yet', style: TextStyle(color: c.textSec)));
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: hist.map((h) {
            final inc = (h['income'] as double) / maxVal;
            final exp = (h['expense'] as double) / maxVal;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child:
                  Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Container(
                      width: 10,
                      height: (inc * 140).clamp(4, 140),
                      decoration: BoxDecoration(
                          color: D.blue,
                          borderRadius: BorderRadius.circular(4))),
                  const SizedBox(width: 3),
                  Container(
                      width: 10,
                      height: (exp * 140).clamp(4, 140),
                      decoration: BoxDecoration(
                          color: D.red,
                          borderRadius: BorderRadius.circular(4))),
                ]),
                const SizedBox(height: 6),
                SizedBox(
                  width: hist.length > 12 ? 30 : 38,
                  child: Text(h['label'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.textMut, fontSize: 10)),
                ),
              ]),
            );
          }).toList()),
    );
  }
}

void _openPremiumAccess(BuildContext context) {
  Navigator.push(
      context, MaterialPageRoute(builder: (_) => const PremiumAccessScreen()));
}

Future<void> _showCancelPremiumDialog(
    BuildContext context, AppState state) async {
  final c = context.app;
  final shouldCancel = await showDialog<bool>(
    context: context,
    builder: (dlg) => AlertDialog(
      backgroundColor: c.dialog,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text('Cancel Premium?',
          style: TextStyle(
              color: c.textPri, fontWeight: FontWeight.w800, fontSize: 18)),
      content: Text(
          state.goals.length > _freeGoalLimit
              ? 'Unlimited Access will be removed. Your existing goals will stay, but you will not be able to add new ones until you have $_freeGoalLimit goals or less.'
              : 'Unlimited Access will be removed and the app will switch back to the free version with ads and a $_freeGoalLimit-goal limit.',
          style: TextStyle(color: c.textSec, height: 1.45)),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(dlg, false),
            child: const Text('Keep Premium')),
        ElevatedButton(
            onPressed: () => Navigator.pop(dlg, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: D.red,
                foregroundColor: Colors.white,
                elevation: 0),
            child: const Text('Cancel Premium')),
      ],
    ),
  );
  if (shouldCancel != true || !context.mounted) return;
  await state.cancelPremium();
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Unlimited Access cancelled.'), backgroundColor: D.orange));
}

void _showGoalLimitPrompt(BuildContext context) {
  final c = context.app;
  showDialog(
      context: context,
      builder: (dlg) => AlertDialog(
            backgroundColor: c.dialog,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Row(children: [
              Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      color: D.yellow.withAlpha(22),
                      borderRadius: BorderRadius.circular(12)),
                  child: const Center(child: AppIcon('logo', size: 22))),
              const SizedBox(width: 12),
              Expanded(
                  child: Text('Free limit reached',
                      style: TextStyle(
                          color: c.textPri,
                          fontWeight: FontWeight.w800,
                          fontSize: 18))),
            ]),
            content: Text(
                'The free version supports up to $_freeGoalLimit savings goals. Upgrade to Unlimited Access to create more goals and remove ads.',
                style: TextStyle(color: c.textSec, height: 1.45)),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(dlg),
                  child: const Text('Later')),
              ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dlg);
                    _openPremiumAccess(context);
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: D.yellow,
                      foregroundColor: Colors.black,
                      elevation: 0),
                  child: const Text('Upgrade')),
            ],
          ));
}

class PremiumAccessScreen extends StatefulWidget {
  const PremiumAccessScreen({super.key});

  @override
  State<PremiumAccessScreen> createState() => _PremiumAccessScreenState();
}

class _PremiumAccessScreenState extends State<PremiumAccessScreen> {
  late PremiumPlan _selectedPlan;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final currentPlan = context.read<AppState>().premiumPlan;
    _selectedPlan =
        currentPlan == PremiumPlan.free ? PremiumPlan.trial : currentPlan;
  }

  Future<void> _activate(AppState state) async {
    setState(() => _saving = true);
    await state.setPremiumPlan(_selectedPlan);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${_selectedPlan.title} connected'),
        backgroundColor: D.green));
    Navigator.pop(context);
  }

  Future<void> _cancelPremium(AppState state) async {
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (dlg) {
        final c = context.app;
        final existingGoals = state.goals.length;
        return AlertDialog(
          backgroundColor: c.dialog,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text('Cancel Unlimited Access?',
              style: TextStyle(
                  color: c.textPri, fontWeight: FontWeight.w800, fontSize: 18)),
          content: Text(
              existingGoals > _freeGoalLimit
                  ? 'Your premium plan will be removed. Your current goals will stay in the app, but you will not be able to create new ones until the total drops to $_freeGoalLimit or less.'
                  : 'Your premium plan will be removed and the app will switch back to the free version with ads and a $_freeGoalLimit-goal limit.',
              style: TextStyle(color: c.textSec, height: 1.45)),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dlg, false),
                child: const Text('Keep Premium')),
            ElevatedButton(
                onPressed: () => Navigator.pop(dlg, true),
                style: ElevatedButton.styleFrom(
                    backgroundColor: D.red,
                    foregroundColor: Colors.white,
                    elevation: 0),
                child: const Text('Cancel Premium')),
          ],
        );
      },
    );
    if (shouldCancel != true || !mounted) return;
    setState(() => _saving = true);
    await state.cancelPremium();
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Unlimited Access cancelled.'),
        backgroundColor: D.orange));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.app;
    return Consumer<AppState>(
      builder: (ctx, s, _) => Scaffold(
        backgroundColor: c.bg,
        appBar: AppBar(
          backgroundColor: c.bg,
          leading: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.pop(context)),
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 106,
                    height: 106,
                    decoration: BoxDecoration(
                        color: c.card,
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                              color: D.yellow.withAlpha(36),
                              blurRadius: 26,
                              offset: const Offset(0, 8))
                        ]),
                    child: const Center(child: AppIcon('logo', size: 68)),
                  ),
                ),
                const SizedBox(height: 22),
                Text('Unlimited Access',
                    style: TextStyle(
                        color: c.textPri,
                        fontSize: 31,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.8)),
                const SizedBox(height: 12),
                _PremiumBenefit(
                    icon: Icons.all_inclusive_rounded,
                    text: 'Unlimited savings goals.'),
                _PremiumBenefit(
                    icon: Icons.history_rounded,
                    text: 'Full goal history in one place.'),
                _PremiumBenefit(
                    icon: Icons.widgets_outlined,
                    text: 'Premium-style planning experience.'),
                _PremiumBenefit(
                    icon: Icons.block_rounded, text: 'No ads in the app.'),
                const SizedBox(height: 24),
                _PremiumPlanOption(
                  selected: _selectedPlan == PremiumPlan.trial,
                  title: PremiumPlan.trial.title,
                  subtitle: PremiumPlan.trial.subtitle,
                  badge: PremiumPlan.trial.badgeLabel,
                  onTap: () =>
                      setState(() => _selectedPlan = PremiumPlan.trial),
                ),
                const SizedBox(height: 12),
                _PremiumPlanOption(
                  selected: _selectedPlan == PremiumPlan.lifetime,
                  title: PremiumPlan.lifetime.title,
                  subtitle: PremiumPlan.lifetime.subtitle,
                  badge: PremiumPlan.lifetime.badgeLabel,
                  onTap: () =>
                      setState(() => _selectedPlan = PremiumPlan.lifetime),
                ),
                const SizedBox(height: 18),
                Center(
                  child: TextButton(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text(
                                'Purchase restore is ready for integration.'))),
                    child: const Text('Restore purchase'),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: c.border)),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                            color: s.isPremium
                                ? D.green.withAlpha(18)
                                : D.yellow.withAlpha(18),
                            borderRadius: BorderRadius.circular(14)),
                        child: Icon(
                            s.isPremium
                                ? Icons.workspace_premium_rounded
                                : Icons.lock_open_rounded,
                            color: s.isPremium ? D.green : D.yellow),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          s.isPremium
                              ? 'Current plan: ${s.premiumPlan.title}'
                              : 'Current plan: Free',
                          style: TextStyle(
                              color: c.textPri,
                              fontWeight: FontWeight.w700,
                              fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _saving ? null : () => _activate(s),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: D.yellow,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18)),
                        elevation: 0),
                    child: _saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.6, color: Colors.black))
                        : Text(
                            s.isPremium && s.premiumPlan == _selectedPlan
                                ? 'Premium Connected'
                                : 'Activate Unlimited Access',
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 15),
                          ),
                  ),
                ),
                if (s.isPremium) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: _saving ? null : () => _cancelPremium(s),
                      style: OutlinedButton.styleFrom(
                          foregroundColor: D.red,
                          side: const BorderSide(color: D.red),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18))),
                      child: const Text('Cancel Premium',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PremiumBenefit extends StatelessWidget {
  final IconData icon;
  final String text;
  const _PremiumBenefit({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final c = context.app;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.border)),
            child: Icon(icon, color: c.textPri, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Text(text,
                  style: TextStyle(
                      color: c.textPri,
                      fontSize: 14,
                      fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

class _PremiumPlanOption extends StatelessWidget {
  final bool selected;
  final String title;
  final String subtitle;
  final String badge;
  final VoidCallback onTap;

  const _PremiumPlanOption(
      {required this.selected,
      required this.title,
      required this.subtitle,
      required this.badge,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.app;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: selected ? const Color(0xFFD8EEFF) : c.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: selected ? const Color(0xFF84C5FF) : c.border,
                width: 1.2)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          color: selected ? Colors.black : c.textPri,
                          fontSize: 20,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: TextStyle(
                          color: selected ? Colors.black87 : c.textSec,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                  color: selected ? const Color(0xFF1E3A8A) : D.orange,
                  borderRadius: BorderRadius.circular(999)),
              child: Text(badge,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: 10),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: selected ? const Color(0xFF3B82F6) : c.textMut,
                      width: 2)),
              child: selected
                  ? const Center(
                      child: CircleAvatar(
                          radius: 5, backgroundColor: Color(0xFF3B82F6)))
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _AdBannerCard extends StatelessWidget {
  final int variant;
  final VoidCallback onTap;
  const _AdBannerCard({required this.variant, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.app;
    final ads = [
      (
        title: 'Sponsored',
        body: 'Round up small expenses into savings automatically.',
        accent: D.yellow
      ),
      (
        title: 'Smart Offer',
        body: 'Track your spending with no cap by upgrading to Premium.',
        accent: D.blue
      ),
      (
        title: 'Savings Boost',
        body: 'Create unlimited goals and remove ads with Unlimited Access.',
        accent: D.green
      ),
      (
        title: 'Partner Tip',
        body: 'Keep your budget focused with a cleaner ad-free experience.',
        accent: D.orange
      ),
    ];
    final ad = ads[variant % ads.length];
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: c.border)),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                      colors: [ad.accent.withAlpha(36), c.surface],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(14)),
              child: Center(
                  child:
                      Icon(Icons.campaign_rounded, color: ad.accent, size: 20)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ad.title,
                      style: TextStyle(
                          color: c.textPri,
                          fontWeight: FontWeight.w800,
                          fontSize: 13)),
                  const SizedBox(height: 2),
                  Text(ad.body,
                      style: TextStyle(
                          color: c.textSec,
                          fontSize: 12,
                          height: 1.35,
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text('Ad',
                style: TextStyle(
                    color: c.textMut,
                    fontWeight: FontWeight.w800,
                    fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _FreePlanGoalsCard extends StatelessWidget {
  final int goalCount;
  final int remainingSlots;
  final VoidCallback onUpgrade;
  const _FreePlanGoalsCard(
      {required this.goalCount,
      required this.remainingSlots,
      required this.onUpgrade});

  @override
  Widget build(BuildContext context) {
    final c = context.app;
    final progress = (goalCount / _freeGoalLimit).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                      color: D.yellow.withAlpha(20),
                      borderRadius: BorderRadius.circular(12)),
                  child: const Center(child: AppIcon('logo', size: 20))),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Free version',
                      style: TextStyle(
                          color: c.textPri,
                          fontWeight: FontWeight.w800,
                          fontSize: 15)),
                  Text(
                      '$goalCount of $_freeGoalLimit goals used • $remainingSlots slots left',
                      style: TextStyle(color: c.textSec, fontSize: 12)),
                ],
              )),
              TextButton(onPressed: onUpgrade, child: const Text('Upgrade'))
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: c.border,
                  valueColor: const AlwaysStoppedAnimation<Color>(D.yellow))),
          const SizedBox(height: 10),
          Text('Unlimited Access removes ads and unlocks unlimited goals.',
              style: TextStyle(color: c.textSec, fontSize: 12.5, height: 1.35)),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// GOALS SCREEN
// ═══════════════════════════════════════════════════════════

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      Consumer<AppState>(builder: (ctx, s, _) {
        final goals = s.goals;
        final c = context.app;
        return Scaffold(
          backgroundColor: c.bg,
          appBar: AppBar(
              title: const Text('Savings Goals'),
              backgroundColor: c.bg,
              actions: [
                _IconBtn(
                    icon: Icons.add,
                    onTap: () {
                      if (s.hasReachedGoalLimit) {
                        _showGoalLimitPrompt(ctx);
                        return;
                      }
                      Navigator.push(
                          ctx,
                          MaterialPageRoute(
                              builder: (_) => const CreateGoalScreen()));
                    }),
                const SizedBox(width: 8)
              ]),
          body: Column(
            children: [
              if (!s.isPremium)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: _FreePlanGoalsCard(
                    goalCount: goals.length,
                    remainingSlots: s.remainingGoalSlots,
                    onUpgrade: () => _openPremiumAccess(ctx),
                  ),
                ),
              Expanded(
                child: goals.isEmpty
                    ? Center(
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                            AppIcon('goal_other', size: 64),
                            const SizedBox(height: 16),
                            Text('No goals yet',
                                style: TextStyle(
                                    color: c.textPri,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 8),
                            Text('Tap + to create your first goal',
                                style: TextStyle(color: c.textSec)),
                          ]))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                        itemCount: goals.length,
                        itemBuilder: (_, i) =>
                            _GoalCard(goal: goals[i], state: s),
                      ),
              ),
            ],
          ),
        );
      });
}

class _GoalCard extends StatelessWidget {
  final Goal goal;
  final AppState state;
  const _GoalCard({required this.goal, required this.state});

  @override
  Widget build(BuildContext context) {
    final cur = state.profile.currency;
    final daysNoDeposit = goal.daysSinceLastDeposit;
    final dailySave = goal.remaining > 0 ? goal.remaining / 30 : 0.0;
    final daysNeeded = dailySave > 0 ? (goal.remaining / dailySave).ceil() : 0;
    final c = context.app;

    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => GoalDetailScreen(goalId: goal.id))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: c.border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                    color: c.input, borderRadius: BorderRadius.circular(14)),
                clipBehavior: Clip.antiAlias,
                child: goal.imageUrl != null
                    ? Image.network(goal.imageUrl!,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                        loadingBuilder: (_, child, progress) {
                          if (progress == null) return child;
                          return Center(
                              child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: c.textMut)));
                        },
                        errorBuilder: (_, __, ___) => Center(
                            child: AppIcon(goal.category.iconType, size: 26)))
                    : Center(child: AppIcon(goal.category.iconType, size: 26))),
            const SizedBox(width: 14),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(goal.name,
                      style: TextStyle(
                          color: c.textPri,
                          fontWeight: FontWeight.w700,
                          fontSize: 16)),
                  const SizedBox(height: 2),
                  Text(goal.category.label,
                      style: TextStyle(color: c.textSec, fontSize: 12)),
                ])),
            if (goal.isDone)
              Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: D.green.withAlpha(25),
                      borderRadius: BorderRadius.circular(20)),
                  child: const Text('✓ Done',
                      style: TextStyle(
                          color: D.green,
                          fontWeight: FontWeight.w700,
                          fontSize: 12)))
            else
              Text('${(goal.progress * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(
                      color: D.yellow,
                      fontWeight: FontWeight.w900,
                      fontSize: 18)),
          ]),
          const SizedBox(height: 14),
          ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                  value: goal.progress,
                  backgroundColor: c.border,
                  valueColor: AlwaysStoppedAnimation<Color>(
                      goal.isDone ? D.green : D.yellow),
                  minHeight: 8)),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('$cur ${_fmt(goal.currentAmount)} saved',
                style: TextStyle(
                    color: c.textPri,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
            Text('$cur ${_fmt(goal.remaining)} left',
                style: TextStyle(color: c.textSec, fontSize: 13)),
          ]),
          // Smart hints
          if (!goal.isDone) ...[
            const SizedBox(height: 10),
            // Daily save tip
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: D.teal.withAlpha(18),
                  borderRadius: BorderRadius.circular(10)),
              child: Row(children: [
                Container(
                    width: 22,
                    height: 22,
                    decoration:
                        BoxDecoration(color: D.teal, shape: BoxShape.circle),
                    child: const Icon(Icons.lightbulb_outline,
                        color: Colors.white, size: 13)),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(
                  'Save $cur ${_fmt(dailySave)}/day → reach goal in $daysNeeded days',
                  style: const TextStyle(
                      color: D.teal, fontSize: 11, fontWeight: FontWeight.w600),
                )),
              ]),
            ),
            // No deposit warning
            if (daysNoDeposit >= 3 && goal.deposits.isNotEmpty) ...[
              const SizedBox(height: 6),
              Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                      color: D.orange.withAlpha(20),
                      borderRadius: BorderRadius.circular(10)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                            color: D.orange, shape: BoxShape.circle),
                        child: const Icon(Icons.access_time,
                            color: Colors.white, size: 13)),
                    const SizedBox(width: 8),
                    Text('No deposit in $daysNoDeposit days',
                        style: const TextStyle(
                            color: D.orange,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ])),
            ],
          ],
        ]),
      ),
    );
  }
}

// ─── Create Goal ───
class CreateGoalScreen extends StatefulWidget {
  final Goal? editGoal;
  const CreateGoalScreen({super.key, this.editGoal});
  @override
  State<CreateGoalScreen> createState() => _CreateGoalState();
}

class _CreateGoalState extends State<CreateGoalScreen> {
  final _nameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  GoalCat _cat = GoalCat.electronics;
  String _cur = 'USD';
  bool _loading = false;
  bool _uploadingImage = false;
  String? _imageUrl;
  Uint8List? _imagePreviewBytes;
  static const _currencies = ['USD', 'EUR', 'GBP', 'JPY', 'CNY', 'KZT', 'RUB'];

  @override
  void initState() {
    super.initState();
    if (widget.editGoal != null) {
      final g = widget.editGoal!;
      _nameCtrl.text = g.name;
      _amountCtrl.text = g.targetAmount.toString();
      _cat = g.category;
      _cur = g.currency;
      _imageUrl = g.imageUrl;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      _snack('Enter a goal name');
      return;
    }
    final parsedAmount = double.tryParse(_amountCtrl.text.replaceAll(',', '.'));
    final amount = parsedAmount == null ? null : _money(parsedAmount);
    if (amount == null || amount <= 0) {
      _snack('Enter a valid amount');
      return;
    }
    final s = context.read<AppState>();
    if (widget.editGoal == null && s.hasReachedGoalLimit) {
      _showGoalLimitPrompt(context);
      return;
    }
    setState(() => _loading = true);
    if (widget.editGoal != null) {
      final g = widget.editGoal!;
      g.name = _nameCtrl.text.trim();
      g.targetAmount = amount;
      g.category = _cat;
      g.currency = _cur;
      g.imageUrl = _imageUrl;
      await s.updateGoal(g);
    } else {
      final created = await s.addGoal(Goal(
          id: const Uuid().v4(),
          name: _nameCtrl.text.trim(),
          targetAmount: amount,
          category: _cat,
          createdAt: DateTime.now(),
          currency: _cur,
          imageUrl: _imageUrl));
      if (!created) {
        if (mounted) {
          setState(() => _loading = false);
          _showGoalLimitPrompt(context);
        }
        return;
      }
    }
    if (mounted) Navigator.pop(context);
  }

  void _snack(String m) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(m), backgroundColor: D.red));

  Future<void> _pickGoalImage() async {
    setState(() => _uploadingImage = true);
    try {
      Uint8List bytes;
      String fileName;
      String? contentType;
      if (kIsWeb) {
        final file = await pickBrowserFile(accept: 'image/*');
        if (file == null) {
          if (mounted) setState(() => _uploadingImage = false);
          return;
        }
        bytes = file.bytes;
        fileName = file.name;
        contentType = file.contentType;
      } else {
        final picker = ImagePicker();
        final picked = await picker.pickImage(source: ImageSource.gallery);
        if (picked == null) {
          if (mounted) setState(() => _uploadingImage = false);
          return;
        }
        bytes = await picked.readAsBytes();
        fileName = picked.name;
        contentType = null;
      }
      if (mounted) {
        setState(() {
          _imagePreviewBytes = bytes;
        });
      }
      final state = context.read<AppState>();
      final previousUrl = _imageUrl;
      final nextUrl = await state.uploadUserFile(
        bytes: bytes,
        folder: 'goal_images',
        fileName: fileName,
        contentType: contentType,
      );
      if (previousUrl != null && previousUrl != nextUrl) {
        await state.deleteStorageFileByUrl(previousUrl);
      }
      if (!mounted) return;
      setState(() {
        _imageUrl = nextUrl;
        _uploadingImage = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _uploadingImage = false);
      _snack('Image upload failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.app;
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
          title: Text(widget.editGoal != null ? 'Edit Goal' : 'New Goal'),
          backgroundColor: c.bg,
          leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 18),
              onPressed: () => Navigator.pop(context))),
      body: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            GestureDetector(
              onTap: _uploadingImage ? null : _pickGoalImage,
              child: Container(
                  width: double.infinity,
                  height: 140,
                  decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: c.border)),
                  clipBehavior: Clip.antiAlias,
                  child: _imagePreviewBytes != null || _imageUrl != null
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            if (_imagePreviewBytes != null)
                              Image.memory(_imagePreviewBytes!,
                                  fit: BoxFit.cover, gaplessPlayback: true)
                            else
                              Image.network(_imageUrl!,
                                  fit: BoxFit.cover, gaplessPlayback: true,
                                  loadingBuilder: (_, child, progress) {
                                if (progress == null) return child;
                                return Center(
                                    child: SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            color:
                                                Colors.white.withAlpha(220))));
                              }),
                            Container(
                                decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                        colors: [
                                  Colors.black.withAlpha(16),
                                  Colors.black.withAlpha(120)
                                ],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter))),
                            Align(
                                alignment: Alignment.bottomLeft,
                                child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Row(children: [
                                      const Icon(Icons.image_outlined,
                                          size: 18, color: Colors.white),
                                      const SizedBox(width: 8),
                                      Text(
                                          _uploadingImage
                                              ? 'Updating image...'
                                              : 'Tap to replace image',
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700)),
                                    ]))),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                              Icon(
                                  _uploadingImage
                                      ? Icons.sync
                                      : Icons.add_photo_alternate_outlined,
                                  size: 36,
                                  color: c.textMut),
                              const SizedBox(height: 6),
                              Text(
                                  _uploadingImage
                                      ? 'Uploading dream image...'
                                      : 'Add dream image',
                                  style: TextStyle(
                                      color: c.textSec,
                                      fontWeight: FontWeight.w600)),
                            ])),
            ),
            const SizedBox(height: 20),
            _FL('Goal Name'),
            const SizedBox(height: 8),
            _FI(
                ctrl: _nameCtrl,
                hint: 'e.g. New iPhone, Dream Vacation...',
                icon: Icons.emoji_objects_outlined),
            const SizedBox(height: 16),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                  flex: 2,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FL('Target Amount'),
                        const SizedBox(height: 8),
                        _FI(
                            ctrl: _amountCtrl,
                            hint: '0.00',
                            icon: Icons.attach_money,
                            keyboard: const TextInputType.numberWithOptions(
                                decimal: true)),
                      ])),
              const SizedBox(width: 10),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    _FL('Currency'),
                    const SizedBox(height: 8),
                    Container(
                        height: 54,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                            color: c.card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: c.border)),
                        child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                                value: _cur,
                                isExpanded: true,
                                dropdownColor: c.dialog,
                                style: TextStyle(
                                    color: c.textPri,
                                    fontWeight: FontWeight.w600),
                                items: _currencies
                                    .map((currency) => DropdownMenuItem(
                                        value: currency, child: Text(currency)))
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) setState(() => _cur = v);
                                }))),
                  ])),
            ]),
            const SizedBox(height: 16),
            _FL('Category'),
            const SizedBox(height: 10),
            Wrap(
                spacing: 8,
                runSpacing: 8,
                children: GoalCat.values.map((cat) {
                  final sel = cat == _cat;
                  return GestureDetector(
                      onTap: () => setState(() => _cat = cat),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                            color: sel ? c.yellow : c.card,
                            borderRadius: BorderRadius.circular(12),
                            border:
                                Border.all(color: sel ? c.yellow : c.border)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          AppIcon(cat.iconType, size: 18),
                          const SizedBox(width: 5),
                          Text(cat.label,
                              style: TextStyle(
                                  color: sel ? Colors.black : c.textSec,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12)),
                        ]),
                      ));
                }).toList()),
            const SizedBox(height: 32),
            SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _loading ? null : _save,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: c.yellow,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 0),
                  child: _loading
                      ? const CircularProgressIndicator(
                          color: Colors.black, strokeWidth: 2)
                      : Text(
                          widget.editGoal != null
                              ? 'Save Changes'
                              : 'Create Goal',
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700)),
                )),
            const SizedBox(height: 40),
          ])),
    );
  }
}

class _FL extends StatelessWidget {
  final String t;
  const _FL(this.t);
  @override
  Widget build(BuildContext context) => Text(t,
      style: TextStyle(
          color: context.app.textSec,
          fontWeight: FontWeight.w700,
          fontSize: 13,
          letterSpacing: 0.3));
}

class _FI extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final IconData icon;
  final TextInputType? keyboard;
  const _FI(
      {required this.ctrl,
      required this.hint,
      required this.icon,
      this.keyboard});
  @override
  Widget build(BuildContext context) {
    final c = context.app;
    return Container(
      decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.border)),
      child: TextField(
          controller: ctrl,
          keyboardType: keyboard,
          style: TextStyle(color: c.textPri, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: c.textMut),
              prefixIcon: Icon(icon, color: c.textSec, size: 20),
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 14, horizontal: 4))),
    );
  }
}

// ─── Goal Detail ───
class GoalDetailScreen extends StatelessWidget {
  final String goalId;
  const GoalDetailScreen({super.key, required this.goalId});

  @override
  Widget build(BuildContext context) =>
      Consumer<AppState>(builder: (ctx, s, _) {
        final c = context.app;
        final goal = s.goalByIdOrNull(goalId);
        if (goal == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (ctx.mounted && Navigator.of(ctx).canPop()) {
              Navigator.of(ctx).pop();
            }
          });
          return Scaffold(backgroundColor: c.bg);
        }
        final cur = s.profile.currency;
        final daysNoDeposit = goal.daysSinceLastDeposit;
        final dailySave =
            goal.remaining > 0 && !goal.isDone ? goal.remaining / 30 : 0.0;
        final daysNeeded =
            dailySave > 0 ? (goal.remaining / dailySave).ceil() : 0;

        return Scaffold(
          backgroundColor: c.bg,
          body: CustomScrollView(slivers: [
            SliverAppBar(
              expandedHeight: 180,
              pinned: true,
              backgroundColor: c.bg,
              leading: IconButton(
                  icon: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                          color: c.card,
                          borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.arrow_back_ios_new, size: 16)),
                  onPressed: () => Navigator.pop(ctx)),
              actions: [
                IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => Navigator.push(
                        ctx,
                        MaterialPageRoute(
                            builder: (_) => CreateGoalScreen(editGoal: goal)))),
                IconButton(
                    icon: const Icon(Icons.delete_outline, color: D.red),
                    onPressed: () => _del(ctx, s, goal)),
              ],
              flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                decoration: BoxDecoration(
                    gradient: LinearGradient(
                        colors: [c.card, c.bg],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (goal.imageUrl != null)
                      Image.network(goal.imageUrl!,
                          fit: BoxFit.cover, gaplessPlayback: true,
                          loadingBuilder: (_, child, progress) {
                        if (progress == null) return child;
                        return Center(
                            child: SizedBox(
                                width: 28,
                                height: 28,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2.4, color: c.textSec)));
                      }, errorBuilder: (_, __, ___) {
                        return const SizedBox.shrink();
                      }),
                    Container(
                        color: c.bg.withAlpha(goal.imageUrl != null ? 120 : 0)),
                    Center(
                        child: Padding(
                            padding: const EdgeInsets.only(top: 40),
                            child: goal.imageUrl == null
                                ? AppIcon(goal.category.iconType, size: 72)
                                : const SizedBox.shrink())),
                  ],
                ),
              )),
            ),
            SliverToBoxAdapter(
                child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Expanded(
                                child: Text(goal.name,
                                    style: TextStyle(
                                        color: c.textPri,
                                        fontSize: 26,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.5))),
                            if (goal.isDone)
                              Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 5),
                                  decoration: BoxDecoration(
                                      color: D.green.withAlpha(25),
                                      borderRadius: BorderRadius.circular(20)),
                                  child: const Text('✓ Complete',
                                      style: TextStyle(
                                          color: D.green,
                                          fontWeight: FontWeight.w700))),
                          ]),
                          const SizedBox(height: 4),
                          Text(goal.category.label,
                              style: TextStyle(color: c.textSec)),
                          const SizedBox(height: 20),
                          // Progress card
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                                color: c.card,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: c.border)),
                            child: Column(children: [
                              Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text('Saved',
                                              style: TextStyle(
                                                  color: c.textSec,
                                                  fontSize: 12)),
                                          const SizedBox(height: 2),
                                          Text(
                                              '$cur ${_fmt(goal.currentAmount)}',
                                              style: TextStyle(
                                                  color: c.textPri,
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w900))
                                        ]),
                                    Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text('Target',
                                              style: TextStyle(
                                                  color: c.textSec,
                                                  fontSize: 12)),
                                          const SizedBox(height: 2),
                                          Text(
                                              '$cur ${_fmt(goal.targetAmount)}',
                                              style: TextStyle(
                                                  color: c.textPri,
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w900))
                                        ]),
                                  ]),
                              const SizedBox(height: 14),
                              Stack(children: [
                                ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: LinearProgressIndicator(
                                        value: goal.progress,
                                        backgroundColor: c.border,
                                        valueColor: AlwaysStoppedAnimation<
                                                Color>(
                                            goal.isDone ? D.green : D.yellow),
                                        minHeight: 20)),
                                Positioned.fill(
                                    child: Center(
                                        child: Text(
                                            '${(goal.progress * 100).toStringAsFixed(1)}%',
                                            style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                                color: Colors.black)))),
                              ]),
                              if (!goal.isDone) ...[
                                const SizedBox(height: 10),
                                Text('$cur ${_fmt(goal.remaining)} remaining',
                                    style: TextStyle(
                                        color: c.textSec, fontSize: 13))
                              ],
                            ]),
                          ),

                          // Smart hints in detail
                          if (!goal.isDone) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                  color: D.teal.withAlpha(18),
                                  borderRadius: BorderRadius.circular(16),
                                  border:
                                      Border.all(color: D.teal.withAlpha(40))),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(children: [
                                      Container(
                                          width: 26,
                                          height: 26,
                                          decoration: BoxDecoration(
                                              color: D.teal,
                                              shape: BoxShape.circle),
                                          child: const Icon(
                                              Icons.lightbulb_outline,
                                              color: Colors.white,
                                              size: 15)),
                                      const SizedBox(width: 8),
                                      const Text('Smart Tips',
                                          style: TextStyle(
                                              color: D.teal,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13)),
                                    ]),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Save $cur ${_fmt(dailySave)}/day → reach goal in $daysNeeded days',
                                      style: TextStyle(
                                          color: c.textPri,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600),
                                    ),
                                    if (daysNoDeposit >= 3 &&
                                        goal.deposits.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Row(children: [
                                        const Icon(Icons.access_time,
                                            color: D.orange, size: 14),
                                        const SizedBox(width: 6),
                                        Text(
                                            'You haven\'t deposited in $daysNoDeposit days',
                                            style: const TextStyle(
                                                color: D.orange,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600)),
                                      ]),
                                    ],
                                    if (s.balance > 0) ...[
                                      const SizedBox(height: 6),
                                      Row(children: [
                                        const Icon(
                                            Icons
                                                .account_balance_wallet_outlined,
                                            color: D.green,
                                            size: 14),
                                        const SizedBox(width: 6),
                                        Expanded(
                                            child: Text(
                                                'You have ${_signedMoney(cur, s.balance)} available to save now',
                                                style: const TextStyle(
                                                    color: D.green,
                                                    fontSize: 12,
                                                    fontWeight:
                                                        FontWeight.w600))),
                                      ]),
                                    ],
                                  ]),
                            ),
                          ],
                          const SizedBox(height: 14),
                          SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => _addDeposit(ctx, goal, s),
                                icon: const Icon(Icons.add, size: 18),
                                label: const Text('Add Money',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w700)),
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: c.yellow,
                                    foregroundColor: Colors.black,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14)),
                                    elevation: 0),
                              )),
                          const SizedBox(height: 24),
                          Text('Deposit History',
                              style: TextStyle(
                                  color: c.textPri,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800)),
                          const SizedBox(height: 12),
                          if (goal.deposits.isEmpty)
                            Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                    color: c.card,
                                    borderRadius: BorderRadius.circular(16)),
                                child: Center(
                                    child: Column(children: [
                                  AppIcon('deposit', size: 36),
                                  const SizedBox(height: 8),
                                  Text('No deposits yet',
                                      style: TextStyle(color: c.textSec))
                                ])))
                          else
                            ...goal.deposits.reversed.map((tx) => Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                      color: c.card,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: c.border)),
                                  child: Row(children: [
                                    Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                            color: D.yellow.withAlpha(25),
                                            borderRadius:
                                                BorderRadius.circular(10)),
                                        child: Center(
                                            child:
                                                AppIcon('deposit', size: 20))),
                                    const SizedBox(width: 10),
                                    Expanded(
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                          Text(tx.note,
                                              style: TextStyle(
                                                  color: c.textPri,
                                                  fontWeight: FontWeight.w600)),
                                          Text(
                                              DateFormat('MMM d, y')
                                                  .format(tx.date),
                                              style: TextStyle(
                                                  color: c.textSec,
                                                  fontSize: 11)),
                                        ])),
                                    Text(
                                        '+${s.profile.currency} ${_fmt(tx.amount)}',
                                        style: const TextStyle(
                                            color: D.green,
                                            fontWeight: FontWeight.w800)),
                                  ]),
                                )),
                          const SizedBox(height: 80),
                        ]))),
          ]),
        );
      });

  void _addDeposit(BuildContext context, Goal goal, AppState s) {
    final ctrl = TextEditingController();
    final nctrl = TextEditingController();
    final c = context.app;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.dialog,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                  child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                          color: c.border,
                          borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              Row(children: [
                AppIcon('deposit', size: 28),
                const SizedBox(width: 10),
                Text('Add to Goal',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: c.textPri))
              ]),
              const SizedBox(height: 16),
              Container(
                  decoration: BoxDecoration(
                      color: c.input,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: D.yellow.withAlpha(120))),
                  child: TextField(
                      controller: ctrl,
                      autofocus: true,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: D.yellow),
                      decoration: InputDecoration(
                          hintText: '0.00',
                          hintStyle: TextStyle(color: D.yellow.withAlpha(80)),
                          prefixText: '${s.profile.currency} ',
                          prefixStyle: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: c.textSec),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14)))),
              const SizedBox(height: 12),
              Container(
                  decoration: BoxDecoration(
                      color: c.input,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.border)),
                  child: TextField(
                      controller: nctrl,
                      style: TextStyle(color: c.textPri),
                      decoration: InputDecoration(
                          hintText: 'Note (optional)',
                          hintStyle: TextStyle(color: c.textSec),
                          prefixIcon:
                              Icon(Icons.note_outlined, color: c.textSec),
                          border: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 14)))),
              const SizedBox(height: 18),
              SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      final parsedAmount =
                          double.tryParse(ctrl.text.replaceAll(',', '.'));
                      final amt =
                          parsedAmount == null ? null : _money(parsedAmount);
                      if (amt == null || amt <= 0) return;
                      final balanceBefore = s.balance;
                      final outcome = await s.depositToGoal(
                          goal.id, amt, nctrl.text.trim());
                      final balanceAfter = s.balance;
                      if (ctx.mounted) {
                        if (outcome.completed) {
                          NotificationService.showGoalComplete(
                              ctx, outcome.goalName);
                        } else if (outcome.milestone != null) {
                          NotificationService.showGoalMilestone(
                              ctx, outcome.goalName, outcome.milestone!);
                        } else {
                          NotificationService.showGoalDeposit(
                              ctx,
                              outcome.goalName,
                              outcome.amount,
                              s.profile.currency);
                        }
                        if (balanceBefore >= 10000 && balanceAfter < 10000) {
                          NotificationService.showLowBalance(
                              ctx, balanceAfter, s.profile.currency);
                        }
                        Navigator.pop(ctx);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: D.yellow,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 0),
                    child: const Text('Add Funds',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                  )),
            ]),
      ),
    );
  }

  void _del(BuildContext context, AppState s, Goal goal) {
    final c = context.app;
    showDialog(
        context: context,
        builder: (dlg) => AlertDialog(
              backgroundColor: c.dialog,
              title: Text('Delete "${goal.name}"?',
                  style:
                      TextStyle(fontWeight: FontWeight.w700, color: c.textPri)),
              content: const Text('This action cannot be undone.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dlg),
                    child: const Text('Cancel')),
                ElevatedButton(
                    onPressed: () async {
                      if (dlg.mounted) Navigator.pop(dlg);
                      if (context.mounted) Navigator.pop(context);
                      await s.deleteGoal(goal.id);
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: D.red, foregroundColor: Colors.white),
                    child: const Text('Delete')),
              ],
            ));
  }
}

// ═══════════════════════════════════════════════════════════
// SETTINGS SCREEN  — monthly limit removed
// ═══════════════════════════════════════════════════════════

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsState();
}

class _SettingsState extends State<SettingsScreen> {
  late TextEditingController _nameCtrl, _emailCtrl;
  bool _savingProfile = false;
  static const _currencies = ['USD', 'EUR', 'GBP', 'JPY', 'CNY', 'KZT', 'RUB'];

  @override
  void initState() {
    super.initState();
    final s = context.read<AppState>();
    _nameCtrl = TextEditingController(text: s.profile.name);
    _emailCtrl = TextEditingController(text: s.profile.email);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile(AppState s) async {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Enter your name'), backgroundColor: D.red));
      return;
    }

    setState(() => _savingProfile = true);
    await s.updateProfile(s.profile.copyWith(name: name, email: email));
    if (!mounted) return;
    setState(() => _savingProfile = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Profile updated'), backgroundColor: D.green));
  }

  @override
  Widget build(BuildContext context) =>
      Consumer<AppState>(builder: (ctx, s, _) {
        final p = s.profile;
        final c = context.app;
        final previewName =
            _nameCtrl.text.trim().isEmpty ? p.name : _nameCtrl.text.trim();
        final previewEmail =
            _emailCtrl.text.trim().isEmpty ? p.email : _emailCtrl.text.trim();
        return Scaffold(
          backgroundColor: c.bg,
          body: SingleChildScrollView(
              child: Column(children: [
            Container(
                padding: const EdgeInsets.fromLTRB(22, 60, 22, 28),
                child: Column(children: [
                  _ProfileAvatar(
                    name: previewName,
                    avatarUrl: p.avatarUrl,
                    size: 80,
                  ),
                  const SizedBox(height: 12),
                  Text(previewName,
                      style: TextStyle(
                          color: c.textPri,
                          fontSize: 20,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(previewEmail, style: TextStyle(color: c.textSec)),
                ])),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: _PremiumStatusCard(
                plan: p.premiumPlan,
                isPremium: p.isPremium,
                onTap: () => _openPremiumAccess(ctx),
              ),
            ),
            _SS(title: 'Profile', children: [
              _SF(
                  label: 'Name',
                  ctrl: _nameCtrl,
                  icon: Icons.person_outline,
                  onChanged: (_) => setState(() {})),
              _SF(
                  label: 'Email',
                  ctrl: _emailCtrl,
                  icon: Icons.email_outlined,
                  keyboard: TextInputType.emailAddress,
                  onChanged: (_) => setState(() {})),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _savingProfile ? null : () => _saveProfile(s),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: c.yellow,
                      foregroundColor: Colors.black,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16))),
                  child: _savingProfile
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.4, color: Colors.black))
                      : const Text('Save Profile Changes',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ),
            _SS(title: 'Preferences', children: [
              _SDrop(
                  icon: Icons.attach_money,
                  label: 'Currency',
                  value: p.currency,
                  items: _currencies,
                  onChanged: (v) {
                    if (v != null) s.updateProfile(p.copyWith(currency: v));
                  }),
              _SR(
                  icon: Icons.notifications_outlined,
                  label: 'Push Notifications',
                  trailing: Switch(
                      value: p.notificationsEnabled,
                      onChanged: (v) =>
                          s.updateProfile(p.copyWith(notificationsEnabled: v)),
                      activeThumbColor: D.yellow)),
              _SR(
                  icon: Icons.wb_sunny_outlined,
                  label: 'Light Theme',
                  trailing: Switch(
                      value: p.lightTheme,
                      onChanged: (v) =>
                          s.updateProfile(p.copyWith(lightTheme: v)),
                      activeThumbColor: D.yellow)),
            ]),
            _SS(title: 'Account', children: [
              _SR(
                  icon: Icons.workspace_premium_outlined,
                  label: p.isPremium
                      ? 'Unlimited Access: ${p.premiumPlan.title}'
                      : 'Connect Unlimited Access',
                  onTap: () => _openPremiumAccess(ctx)),
              if (p.isPremium)
                _SR(
                    icon: Icons.cancel_outlined,
                    label: 'Cancel Premium',
                    labelColor: D.red,
                    iconColor: D.red,
                    onTap: () => _showCancelPremiumDialog(ctx, s)),
              _SR(
                  icon: Icons.help_outline,
                  label: 'Help & Support',
                  onTap: () => ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(
                          content: Text('Help center coming soon!')))),
              _SR(
                  icon: Icons.privacy_tip_outlined,
                  label: 'Privacy Policy',
                  onTap: () {}),
              _SR(
                  icon: Icons.logout,
                  label: 'Sign Out',
                  labelColor: D.red,
                  iconColor: D.red,
                  onTap: () => showDialog(
                      context: ctx,
                      builder: (dlg) => AlertDialog(
                            backgroundColor: c.dialog,
                            title: Text('Sign Out?',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: c.textPri)),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(dlg),
                                  child: const Text('Cancel')),
                              ElevatedButton(
                                  onPressed: () async {
                                    Navigator.pop(dlg);
                                    await s.logout();
                                  },
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: D.red,
                                      foregroundColor: Colors.white),
                                  child: const Text('Sign Out')),
                            ],
                          ))),
            ]),
            const SizedBox(height: 100),
          ])),
        );
      });
}

class _PremiumStatusCard extends StatelessWidget {
  final PremiumPlan plan;
  final bool isPremium;
  final VoidCallback onTap;

  const _PremiumStatusCard(
      {required this.plan, required this.isPremium, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.app;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            gradient: LinearGradient(
                colors: isPremium
                    ? [const Color(0xFF1D4ED8), const Color(0xFF0F172A)]
                    : [c.card, c.surface],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: isPremium ? const Color(0xFF60A5FA) : c.border)),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                  color: isPremium
                      ? Colors.white.withAlpha(14)
                      : D.yellow.withAlpha(20),
                  borderRadius: BorderRadius.circular(18)),
              child: const Center(child: AppIcon('logo', size: 28)),
            ),
            const SizedBox(width: 14),
            Expanded(
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isPremium ? 'Unlimited Access active' : 'Free version',
                    style: TextStyle(
                        color: isPremium ? Colors.white : c.textPri,
                        fontSize: 16,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(
                    isPremium
                        ? '${plan.title} plan connected through your profile.'
                        : 'You can create up to $_freeGoalLimit goals and ads stay enabled.',
                    style: TextStyle(
                        color:
                            isPremium ? Colors.white.withAlpha(180) : c.textSec,
                        height: 1.35,
                        fontSize: 12.5)),
              ],
            )),
            const SizedBox(width: 10),
            Icon(Icons.chevron_right,
                color: isPremium ? Colors.white : c.textMut),
          ],
        ),
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  final String name;
  final String? avatarUrl;
  final double size;

  const _ProfileAvatar(
      {required this.name, required this.avatarUrl, this.size = 80});

  @override
  Widget build(BuildContext context) {
    final initials = name.trim().isEmpty
        ? 'P'
        : name
            .trim()
            .split(RegExp(r'\s+'))
            .where((part) => part.isNotEmpty)
            .take(2)
            .map((part) => part[0].toUpperCase())
            .join();
    final radius = BorderRadius.circular(size * 0.32);
    final cleanAvatar = avatarUrl?.trim();

    if (cleanAvatar != null && cleanAvatar.isNotEmpty) {
      return Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: radius, color: D.surface),
        child: Image.network(
          cleanAvatar,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          loadingBuilder: (_, child, progress) {
            if (progress == null) return child;
            return Center(
                child: SizedBox(
                    width: size * 0.22,
                    height: size * 0.22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white.withAlpha(190))));
          },
          errorBuilder: (_, __, ___) =>
              _ProfileAvatar(name: name, avatarUrl: null, size: size),
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFFF5E642), Color(0xFFD9A914)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
                color: D.yellow.withAlpha(34),
                blurRadius: 24,
                offset: const Offset(0, 8))
          ]),
      child: Center(
          child: Text(initials,
              style: TextStyle(
                  color: Colors.black,
                  fontSize: size * 0.34,
                  fontWeight: FontWeight.w900))),
    );
  }
}

class _SS extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SS({required this.title, required this.children});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(title.toUpperCase(),
                style: TextStyle(
                    color: context.app.textMut,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2))),
        Container(
            decoration: BoxDecoration(
                color: context.app.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: context.app.border)),
            child: Column(
                children: List.generate(
                    children.length,
                    (i) => Column(children: [
                          children[i],
                          if (i < children.length - 1)
                            Divider(
                                height: 1,
                                color: context.app.border,
                                indent: 16)
                        ])))),
      ]));
}

class _SR extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? labelColor, iconColor;
  const _SR(
      {required this.icon,
      required this.label,
      this.trailing,
      this.onTap,
      this.labelColor,
      this.iconColor});
  @override
  Widget build(BuildContext context) => ListTile(
      onTap: onTap,
      leading: Icon(icon, color: iconColor ?? D.yellow, size: 22),
      title: Text(label,
          style: TextStyle(
              color: labelColor ?? context.app.textPri,
              fontWeight: FontWeight.w600)),
      trailing: trailing ??
          (onTap != null
              ? Icon(Icons.chevron_right, color: context.app.textMut)
              : null),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4));
}

class _SF extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final IconData icon;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboard;
  const _SF(
      {required this.label,
      required this.ctrl,
      required this.icon,
      this.onChanged,
      this.keyboard});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(children: [
        Icon(icon, color: D.yellow, size: 20),
        const SizedBox(width: 12),
        Expanded(
            child: TextField(
                controller: ctrl,
                keyboardType: keyboard,
                style: TextStyle(
                    color: context.app.textPri, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                    labelText: label,
                    labelStyle: TextStyle(color: context.app.textSec),
                    border: InputBorder.none,
                    isDense: true),
                onChanged: onChanged)),
      ]));
}

class _SDrop extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final List<String> items;
  final Function(String?) onChanged;
  const _SDrop(
      {required this.icon,
      required this.label,
      required this.value,
      required this.items,
      required this.onChanged});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(children: [
        Icon(icon, color: D.yellow, size: 20),
        const SizedBox(width: 12),
        Expanded(
            child: Text(label,
                style: TextStyle(
                    color: context.app.textPri, fontWeight: FontWeight.w600))),
        DropdownButtonHideUnderline(
            child: DropdownButton<String>(
                value: value,
                dropdownColor: context.app.dialog,
                style: TextStyle(
                    color: context.app.textPri, fontWeight: FontWeight.w700),
                items: items
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: onChanged)),
      ]));
}

// ═══════════════════════════════════════════════════════════
// SHARED HELPERS
// ═══════════════════════════════════════════════════════════

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final int badgeCount;
  const _IconBtn(
      {required this.icon, required this.onTap, this.badgeCount = 0});
  @override
  Widget build(BuildContext context) => GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
                color: context.app.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.app.border)),
            child: Icon(icon, color: context.app.textSec, size: 18),
          ),
          if (badgeCount > 0)
            Positioned(
              right: -4,
              top: -4,
              child: Container(
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                    color: D.yellow,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: context.app.bg, width: 1.4)),
                child: Text(
                  badgeCount > 99 ? '99+' : '$badgeCount',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.black,
                      fontSize: 9,
                      fontWeight: FontWeight.w800),
                ),
              ),
            ),
        ],
      ));
}

int _moneyUnits(double value) => (value * 100).round();

double _moneyFromUnits(int units) => units / 100;

double _money(double value) => _moneyFromUnits(_moneyUnits(value));

double _sumMoney(Iterable<double> values) {
  var total = 0;
  for (final value in values) {
    total += _moneyUnits(value);
  }
  return _moneyFromUnits(total);
}

int? _milestoneReached(double beforeProgress, double afterProgress) {
  for (final milestone in [75, 50, 25]) {
    final threshold = milestone / 100;
    if (beforeProgress < threshold && afterProgress >= threshold) {
      return milestone;
    }
  }
  return null;
}

String _moneyLabel(String currency, double amount,
    {bool currencyLast = false}) {
  final formatted = _fmt(amount);
  return currencyLast ? '$formatted $currency' : '$currency $formatted';
}

String _signedMoney(String currency, double amount) {
  final sign = amount < 0 ? '-' : '';
  return '$sign$currency ${_fmt(amount.abs())}';
}

String _fmt(double v) {
  final value = _money(v);
  final isWhole = value == value.roundToDouble();
  final formatter = NumberFormat(isWhole ? '#,##0' : '#,##0.00', 'en_US');
  return formatter.format(value).replaceAll(',', ' ');
}
