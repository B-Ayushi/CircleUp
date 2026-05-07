import 'dart:math' as math;

import 'package:circleup/theme.dart';
import 'package:flutter/material.dart';

class AppGradientBackground extends StatelessWidget {
  const AppGradientBackground({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF7F3FF),
            AppColors.cloud,
            AppColors.cloudAlt,
          ],
          stops: [0, 0.46, 1],
        ),
      ),
      child: child,
    );
  }
}

class AccentPill extends StatelessWidget {
  const AccentPill({
    super.key,
    required this.label,
    this.icon,
    this.color = AppColors.violet,
    this.foreground,
  });

  final String label;
  final IconData? icon;
  final Color color;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final textColor = foreground ?? AppColors.ink;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class SoftIconButton extends StatelessWidget {
  const SoftIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.badgeCount = 0,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final int badgeCount;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Tooltip(
          message: tooltip ?? '',
          child: IconButton(
            onPressed: onPressed,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.88),
              foregroundColor: AppColors.ink,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.line),
              ),
            ),
            icon: Icon(icon),
          ),
        ),
        if (badgeCount > 0)
          Positioned(
            top: -3,
            right: -3,
            child: Container(
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              padding: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: AppColors.coral,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white, width: 2),
              ),
              alignment: Alignment.center,
              child: Text(
                badgeCount > 9 ? '9+' : '$badgeCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.radius = 28,
    this.background = AppColors.violet,
  });

  final String name;
  final String? imageUrl;
  final double radius;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = imageUrl != null && imageUrl!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [background, AppColors.cyan],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: Colors.white,
        backgroundImage: hasPhoto ? NetworkImage(imageUrl!) : null,
        child: hasPhoto
            ? null
            : Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: TextStyle(
                  color: background,
                  fontSize: radius * 0.78,
                  fontWeight: FontWeight.w900,
                ),
              ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 12),
          trailing!,
        ],
      ],
    );
  }
}

class CircleUpIllustration extends StatelessWidget {
  const CircleUpIllustration({
    super.key,
    this.height = 180,
    this.compact = false,
  });

  final double height;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _CircleUpIllustrationPainter(compact: compact),
      ),
    );
  }
}

class _CircleUpIllustrationPainter extends CustomPainter {
  const _CircleUpIllustrationPainter({required this.compact});

  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF43C6DB),
          Color(0xFF7C5CFF),
        ],
      ).createShader(rect);

    final radius = Radius.circular(compact ? 22 : 32);
    final clip = RRect.fromRectAndRadius(rect, radius);
    canvas.save();
    canvas.clipRRect(clip);
    canvas.drawRect(rect, skyPaint);

    final waterPaint = Paint()..color = const Color(0xFF1F8EA5);
    final water = Path()
      ..moveTo(0, size.height * 0.48)
      ..cubicTo(
        size.width * 0.18,
        size.height * 0.38,
        size.width * 0.32,
        size.height * 0.58,
        size.width * 0.52,
        size.height * 0.48,
      )
      ..cubicTo(
        size.width * 0.72,
        size.height * 0.38,
        size.width * 0.82,
        size.height * 0.57,
        size.width,
        size.height * 0.45,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(water, waterPaint);

    final fieldPaint = Paint()..color = const Color(0xFFB9F2D8);
    final field = Path()
      ..moveTo(0, size.height * 0.69)
      ..quadraticBezierTo(
        size.width * 0.34,
        size.height * 0.61,
        size.width * 0.58,
        size.height * 0.72,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.82,
        size.width,
        size.height * 0.68,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(field, fieldPaint);

    final roadPaint = Paint()..color = Colors.white.withValues(alpha: 0.75);
    final road = Path()
      ..moveTo(size.width * 0.10, size.height)
      ..quadraticBezierTo(
        size.width * 0.42,
        size.height * 0.70,
        size.width * 0.78,
        size.height,
      )
      ..lineTo(size.width * 0.63, size.height)
      ..quadraticBezierTo(
        size.width * 0.40,
        size.height * 0.78,
        size.width * 0.24,
        size.height,
      )
      ..close();
    canvas.drawPath(road, roadPaint);

    _drawCard(
      canvas,
      Rect.fromLTWH(
        size.width * 0.12,
        size.height * 0.15,
        size.width * 0.24,
        size.height * 0.22,
      ),
      const Color(0xFFFFF4B8),
    );
    _drawCard(
      canvas,
      Rect.fromLTWH(
        size.width * 0.54,
        size.height * 0.19,
        size.width * 0.30,
        size.height * 0.24,
      ),
      const Color(0xFFFFD8E0),
    );

    _drawAvatar(canvas, Offset(size.width * 0.23, size.height * 0.17),
        AppColors.mango, size.shortestSide * 0.055);
    _drawAvatar(canvas, Offset(size.width * 0.50, size.height * 0.13),
        AppColors.coral, size.shortestSide * 0.05);
    _drawAvatar(canvas, Offset(size.width * 0.78, size.height * 0.21),
        AppColors.mint, size.shortestSide * 0.052);

    final pinPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(size.width * 0.24, size.height * 0.54)
      ..cubicTo(
        size.width * 0.35,
        size.height * 0.44,
        size.width * 0.50,
        size.height * 0.66,
        size.width * 0.65,
        size.height * 0.55,
      )
      ..cubicTo(
        size.width * 0.75,
        size.height * 0.48,
        size.width * 0.83,
        size.height * 0.60,
        size.width * 0.91,
        size.height * 0.52,
      );
    canvas.drawPath(path, pinPaint);

    _drawPerson(canvas, Offset(size.width * 0.46, size.height * 0.67),
        size.shortestSide * 0.25);
    _drawPerson(canvas, Offset(size.width * 0.74, size.height * 0.73),
        size.shortestSide * 0.19);

    canvas.restore();

    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawRRect(clip.deflate(0.7), borderPaint);
  }

  void _drawCard(Canvas canvas, Rect rect, Color color) {
    final paint = Paint()..color = color.withValues(alpha: 0.88);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(14)),
      paint,
    );
    final linePaint = Paint()
      ..color = AppColors.ink.withValues(alpha: 0.10)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(rect.topLeft + const Offset(12, 12),
        rect.topRight + const Offset(-12, 12), linePaint);
    canvas.drawLine(rect.topLeft + const Offset(12, 24),
        rect.topRight + const Offset(-26, 24), linePaint);
  }

  void _drawAvatar(Canvas canvas, Offset center, Color color, double radius) {
    canvas.drawCircle(
      center,
      radius + 3,
      Paint()..color = Colors.white.withValues(alpha: 0.86),
    );
    canvas.drawCircle(center, radius, Paint()..color = color);
    canvas.drawCircle(
      center + Offset(0, -radius * 0.20),
      radius * 0.26,
      Paint()..color = Colors.white,
    );
    canvas.drawArc(
      Rect.fromCircle(
        center: center + Offset(0, radius * 0.34),
        radius: radius * 0.46,
      ),
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _drawPerson(Canvas canvas, Offset feet, double scale) {
    final skin = Paint()..color = const Color(0xFFFFC7A3);
    final shirt = Paint()..color = AppColors.ink;
    final pants = Paint()..color = AppColors.coral;
    final stroke = Paint()
      ..color = AppColors.ink
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final head = Offset(feet.dx, feet.dy - scale * 0.54);
    canvas.drawCircle(head, scale * 0.10, skin);
    canvas.drawLine(
      Offset(feet.dx, feet.dy - scale * 0.42),
      Offset(feet.dx - scale * 0.04, feet.dy - scale * 0.20),
      stroke,
    );
    canvas.drawLine(
      Offset(feet.dx - scale * 0.03, feet.dy - scale * 0.38),
      Offset(feet.dx - scale * 0.18, feet.dy - scale * 0.30),
      stroke,
    );
    canvas.drawLine(
      Offset(feet.dx + scale * 0.02, feet.dy - scale * 0.37),
      Offset(feet.dx + scale * 0.14, feet.dy - scale * 0.49),
      stroke,
    );

    final body = Path()
      ..moveTo(feet.dx - scale * 0.09, feet.dy - scale * 0.42)
      ..lineTo(feet.dx + scale * 0.11, feet.dy - scale * 0.42)
      ..lineTo(feet.dx + scale * 0.07, feet.dy - scale * 0.22)
      ..lineTo(feet.dx - scale * 0.12, feet.dy - scale * 0.22)
      ..close();
    canvas.drawPath(body, shirt);

    canvas.drawLine(
      Offset(feet.dx - scale * 0.03, feet.dy - scale * 0.22),
      Offset(feet.dx - scale * 0.13, feet.dy - scale * 0.02),
      pants..strokeWidth = 4,
    );
    canvas.drawLine(
      Offset(feet.dx + scale * 0.04, feet.dy - scale * 0.22),
      Offset(feet.dx + scale * 0.16, feet.dy - scale * 0.02),
      pants..strokeWidth = 4,
    );

    final boardPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(feet.dx - scale * 0.25, feet.dy),
      Offset(feet.dx + scale * 0.25, feet.dy),
      boardPaint,
    );
    canvas.drawCircle(
      Offset(feet.dx - scale * 0.14, feet.dy + 3),
      2.4,
      Paint()..color = AppColors.ink,
    );
    canvas.drawCircle(
      Offset(feet.dx + scale * 0.16, feet.dy + 3),
      2.4,
      Paint()..color = AppColors.ink,
    );
  }

  @override
  bool shouldRepaint(covariant _CircleUpIllustrationPainter oldDelegate) {
    return oldDelegate.compact != compact;
  }
}
