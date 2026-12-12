part of 'city_scene.dart';

// Shared shapes ---------------------------------------------------------------

/// A row of snowy mountains far behind (the Alps, seen from the city).
void _mountains(_Ctx c, Size size, double horizon) {
  final w = size.width, h = size.height;
  final rock = Color.lerp(c.sky.far, Colors.white, c.night ? 0.05 : 0.3)!;
  final snow = Colors.white.withValues(alpha: c.night ? 0.35 : 0.9);
  const peaks = [
    (0.0, 0.62),
    (0.12, 0.44),
    (0.22, 0.56),
    (0.34, 0.4),
    (0.48, 0.58),
    (0.62, 0.46),
    (0.76, 0.6),
    (0.88, 0.42),
    (1.0, 0.55),
  ];
  final m = Path()..moveTo(0, horizon);
  for (final (x, y) in peaks) {
    m.lineTo(w * x, h * y);
  }
  m
    ..lineTo(w, horizon)
    ..close();
  c.canvas.drawPath(m, c.fill(rock));
  for (final (x, y) in peaks.skip(1).take(peaks.length - 2)) {
    if (y > 0.5) continue;
    final p = Offset(w * x, h * y);
    final d = h * 0.05;
    c.canvas.drawPath(
        Path()
          ..moveTo(p.dx, p.dy)
          ..lineTo(p.dx + d * 0.9, p.dy + d)
          ..lineTo(p.dx + d * 0.2, p.dy + d * 0.7)
          ..lineTo(p.dx - d * 0.3, p.dy + d)
          ..lineTo(p.dx - d * 0.9, p.dy + d)
          ..close(),
        c.fill(snow));
  }
}

/// The upper half of an ellipse (a dome) centred on its base line.
void _dome(_Ctx c, _L l, double x, double y, double rx, double ry, Color col) {
  c.canvas.drawArc(
      Rect.fromCenter(
          center: l.o(x, y), width: l.s(rx * 2), height: l.s(ry * 2)),
      math.pi,
      math.pi,
      true,
      c.fill(col));
}

/// A window or gate with a round top.
void _arch(
    _Ctx c, _L l, double x0, double y0, double x1, double y1, Color col) {
  final r = Radius.circular(l.s((x1 - x0) / 2));
  c.canvas.drawRRect(
      RRect.fromRectAndCorners(l.r(x0, y0, x1, y1), topLeft: r, topRight: r),
      c.fill(col));
}

/// A slim pointed spire from [y0] to [y1].
void _spire(_Ctx c, _L l, double x, double y0, double y1, double w, Color col) {
  c.canvas.drawPath(
      l.poly([(x - w / 2, y0), (x, y1), (x + w / 2, y0)]), c.fill(col));
}

/// A palm: a thin bent trunk and drooping fronds.
void _palm(_Ctx c, _L l, double x, double top, double lean) {
  final trunk = c.shade(const Color(0xFF7A5A3C));
  final leaf = c.shade(const Color(0xFF2F6B45));
  final head = l.o(x + lean, top);
  final base = l.o(x, 0);
  final ctrl = l.o(x + lean * 0.2, top * 0.5);
  c.canvas.drawPath(
      Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(ctrl.dx, ctrl.dy, head.dx, head.dy),
      _stroke(trunk, math.max(1.5, l.s(0.03))));
  final sway = math.sin(c.t * 1.3 + x) * 0.03;
  for (var k = 0; k < 7; k++) {
    final a = -math.pi + k * math.pi / 6;
    final tip = head +
        Offset(math.cos(a) * l.s(0.22), -math.sin(a) * l.s(0.08) + l.s(0.09));
    final mid = head +
        Offset(
            math.cos(a) * l.s(0.12), -l.s(0.07 + sway * (k.isEven ? 1 : -1)));
    c.canvas.drawPath(
        Path()
          ..moveTo(head.dx, head.dy)
          ..quadraticBezierTo(mid.dx, mid.dy, tip.dx, tip.dy),
        _stroke(leaf, math.max(1.5, l.s(0.03))));
  }
}

/// Lit or dim window grid inside a rectangle.
void _windows(_Ctx c, _L l, double x0, double y0, double x1, double y1,
    double dx, double dy, Color dayColor,
    {double fill = 0.5, int seed = 0}) {
  var i = seed;
  for (var y = y0; y < y1 - dy * 0.4; y += dy) {
    for (var x = x0; x < x1 - dx * 0.4; x += dx) {
      c.canvas.drawRect(l.r(x, y, x + dx * fill, y + dy * fill),
          c.fill(c.window(i++, dayColor)));
    }
  }
}

// --- Vienna: the Riesenrad, Stephansdom behind ------------------------------

class _Vienna extends _Landmark {
  const _Vienna();

  @override
  double get height => 0.72;
  @override
  double get aspect => 1.0;
  @override
  _Ground get ground => _Ground.square;
  @override
  _Houses get houses => const _Houses(
      _Roof.mansard,
      [Color(0xFFF1E3B8), Color(0xFFEADCC8), Color(0xFFF3E9D6)],
      Color(0xFF5E8F7E));
  @override
  _Vehicle? get vehicle => const _Vehicle(_VehicleKind.tram, Color(0xFFD2232A));

  @override
  void paintFar(_Ctx c, Size size, double horizon) {
    // Stephansdom: steep roof and its tall south tower.
    final h = size.height, x = size.width * 0.14;
    final col = _farDark(c);
    c.canvas.drawPath(
        Path()
          ..moveTo(x - h * 0.02, horizon - h * 0.16)
          ..lineTo(x + h * 0.04, horizon - h * 0.3)
          ..lineTo(x + h * 0.2, horizon - h * 0.3)
          ..lineTo(x + h * 0.26, horizon - h * 0.16)
          ..close(),
        c.fill(col));
    c.canvas.drawPath(
        Path()
          ..moveTo(x - h * 0.04, horizon)
          ..lineTo(x - h * 0.04, horizon - h * 0.3)
          ..lineTo(x - h * 0.005, horizon - h * 0.62)
          ..lineTo(x + h * 0.03, horizon - h * 0.3)
          ..lineTo(x + h * 0.03, horizon)
          ..close(),
        c.fill(col));
  }

  @override
  void paint(_Ctx c, _L l) {
    final steel = c.flood(const Color(0xFF6E7880));
    final hub = l.o(0, 0.53);
    final r = l.s(0.43);
    final thin = _stroke(steel, math.max(0.6, l.s(0.006)));
    // Legs.
    for (final dx in [-0.3, 0.3]) {
      c.canvas
          .drawLine(l.o(dx, 0), hub, _stroke(steel, math.max(1.2, l.s(0.018))));
    }
    final turn = c.t * 0.04;
    for (var k = 0; k < 30; k++) {
      final a = turn + k * math.pi / 15;
      c.canvas.drawLine(hub, hub + Offset(math.cos(a), math.sin(a)) * r, thin);
    }
    c.canvas.drawCircle(hub, r, _stroke(steel, math.max(1, l.s(0.014))));
    c.canvas
        .drawCircle(hub, r * 0.92, _stroke(steel, math.max(0.8, l.s(0.008))));
    c.canvas.drawCircle(hub, l.s(0.03), c.fill(steel));
    // The red cabins hang upright.
    for (var k = 0; k < 15; k++) {
      final a = turn + k * 2 * math.pi / 15;
      final p = hub + Offset(math.cos(a), math.sin(a)) * r;
      final cabin =
          Rect.fromLTWH(p.dx - l.s(0.035), p.dy, l.s(0.07), l.s(0.05));
      c.canvas.drawRRect(
          RRect.fromRectAndRadius(cabin, Radius.circular(l.s(0.008))),
          c.fill(c.flood(const Color(0xFFC8382F))));
      c.canvas.drawRect(cabin.deflate(l.s(0.012)),
          c.fill(c.night ? _Ctx.lamp : const Color(0xFFF3E6D0)));
    }
    if (c.night) {
      for (var k = 0; k < 40; k++) {
        final a = turn + k * math.pi / 20;
        c.canvas.drawCircle(hub + Offset(math.cos(a), math.sin(a)) * r,
            l.s(0.007), c.fill(_Ctx.lamp));
      }
    }
    c.canvas.drawRect(
        l.r(-0.24, 0, 0.24, 0.08), c.fill(c.flood(const Color(0xFFE8DCC2))));
    c.canvas.drawPath(l.poly(const [(-0.26, 0.08), (0, 0.13), (0.26, 0.08)]),
        c.fill(c.shade(const Color(0xFF5E8F7E))));
  }
}

// --- Zurich: Grossmünster by the Limmat, the Alps behind --------------------

class _Zurich extends _Landmark {
  const _Zurich();

  @override
  double get height => 0.64;
  @override
  double get aspect => 1.3;
  @override
  (double, double) get clear => (0.82, 0.5);
  @override
  _Ground get ground => _Ground.water;
  @override
  _Houses get houses => const _Houses(
      _Roof.gable,
      [
        Color(0xFFEFD9B4),
        Color(0xFFD8C6A8),
        Color(0xFFC9D6D8),
        Color(0xFFF0E6D2)
      ],
      Color(0xFF7A4A3A));

  @override
  void paintFar(_Ctx c, Size size, double horizon) =>
      _mountains(c, size, horizon);

  @override
  void paint(_Ctx c, _L l) {
    final stone = c.flood(const Color(0xFFE6DCC4));
    final dark = c.flood(const Color(0xFFC9BC9E));
    final cap = c.shade(const Color(0xFF5F6B70));
    final glass = c.night ? _Ctx.lamp : c.shade(const Color(0xFF6E6658));
    // Fraumünster's slim green spire on the left.
    c.canvas.drawRect(l.r(-0.74, 0, -0.64, 0.52), c.fill(dark));
    _spire(c, l, -0.69, 0.52, 0.92, 0.1, c.flood(const Color(0xFF4F8A74)));
    // The church and its two towers.
    c.canvas.drawRect(l.r(-0.36, 0, 0.36, 0.4), c.fill(stone));
    c.canvas.drawPath(l.poly(const [(-0.38, 0.4), (0, 0.5), (0.38, 0.4)]),
        c.fill(c.shade(const Color(0xFF7A4A3A))));
    _arch(c, l, -0.05, 0, 0.05, 0.16, c.shade(const Color(0xFF4A4238)));
    for (final x in [-0.15, 0.15]) {
      c.canvas.drawRect(l.r(x - 0.08, 0, x + 0.08, 0.72), c.fill(stone));
      c.canvas.drawRect(l.r(x + 0.04, 0, x + 0.08, 0.72), c.fill(dark));
      for (final y in [0.42, 0.56]) {
        _arch(c, l, x - 0.035, y, x - 0.005, y + 0.08, glass);
        _arch(c, l, x + 0.005, y, x + 0.035, y + 0.08, glass);
      }
      c.canvas.drawRect(l.r(x - 0.085, 0.72, x + 0.085, 0.75), c.fill(dark));
      _dome(c, l, x, 0.75, 0.085, 0.09, cap);
      c.canvas.drawRect(l.r(x - 0.012, 0.83, x + 0.012, 0.9), c.fill(cap));
      c.canvas.drawCircle(
          l.o(x, 0.91), l.s(0.012), c.fill(const Color(0xFFE0B64A)));
    }
  }
}

// --- Amsterdam: canal houses and a bridge -----------------------------------

class _Amsterdam extends _Landmark {
  const _Amsterdam();

  @override
  double get height => 0.62;
  @override
  double get aspect => 1.4;
  @override
  (double, double) get clear => (0.72, 0.72);
  @override
  bool get trees => false;
  @override
  _Ground get ground => _Ground.water;
  @override
  _Houses get houses => const _Houses(
      _Roof.gable,
      [
        Color(0xFF7A4030),
        Color(0xFF8C4B32),
        Color(0xFF5E3A2E),
        Color(0xFFA66A3F)
      ],
      Color(0xFF3D3A3C));

  @override
  void paint(_Ctx c, _L l) {
    const fronts = [
      (-0.56, 0.78, Color(0xFF6E3B2A), 0),
      (-0.28, 0.92, Color(0xFF2F4F45), 1),
      (0.0, 0.84, Color(0xFF8C4B32), 2),
      (0.28, 0.96, Color(0xFF3A3A3A), 0),
      (0.56, 0.8, Color(0xFFA66A3F), 1),
    ];
    final white = c.flood(const Color(0xFFF4EFE6));
    var i = 0;
    for (final (x, top, color, gable) in fronts) {
      const hw = 0.14;
      final wall = c.flood(color);
      final body = top - 0.16;
      c.canvas.drawRect(l.r(x - hw, 0, x + hw, body), c.fill(wall));
      switch (gable) {
        case 0: // Step gable.
          c.canvas.drawPath(
              l.poly([
                (x - hw, body),
                (x - hw, body + 0.04),
                (x - 0.09, body + 0.04),
                (x - 0.09, body + 0.09),
                (x - 0.045, body + 0.09),
                (x - 0.045, top),
                (x + 0.045, top),
                (x + 0.045, body + 0.09),
                (x + 0.09, body + 0.09),
                (x + 0.09, body + 0.04),
                (x + hw, body + 0.04),
                (x + hw, body),
              ]),
              c.fill(wall));
        case 1: // Neck gable with curls.
          c.canvas.drawPath(
              l.poly([
                (x - hw, body),
                (x - 0.06, body + 0.06),
                (x - 0.06, top - 0.02),
                (x, top),
                (x + 0.06, top - 0.02),
                (x + 0.06, body + 0.06),
                (x + hw, body),
              ]),
              c.fill(wall));
          c.canvas
              .drawCircle(l.o(x - 0.09, body + 0.03), l.s(0.02), c.fill(white));
          c.canvas
              .drawCircle(l.o(x + 0.09, body + 0.03), l.s(0.02), c.fill(white));
        default: // Bell gable.
          final a = l.o(x - hw, body), b = l.o(x + hw, body);
          final p = Path()
            ..moveTo(a.dx, a.dy)
            ..cubicTo(
                l.o(x - 0.1, body + 0.1).dx,
                l.o(x - 0.1, body + 0.1).dy,
                l.o(x - 0.05, top).dx,
                l.o(x - 0.05, top).dy,
                l.o(x, top).dx,
                l.o(x, top).dy)
            ..cubicTo(
                l.o(x + 0.05, top).dx,
                l.o(x + 0.05, top).dy,
                l.o(x + 0.1, body + 0.1).dx,
                l.o(x + 0.1, body + 0.1).dy,
                b.dx,
                b.dy)
            ..close();
          c.canvas.drawPath(p, c.fill(wall));
      }
      // The hoist beam and white-framed windows.
      c.canvas.drawRect(l.r(x - 0.01, top - 0.05, x + 0.01, top - 0.02),
          c.fill(c.shade(const Color(0xFF2A2522))));
      for (var y = 0.14; y < body - 0.05; y += 0.12) {
        for (final dx in [-0.08, -0.02, 0.04]) {
          final win = l.r(x + dx, y, x + dx + 0.045, y + 0.08);
          c.canvas.drawRect(win.inflate(l.s(0.006)), c.fill(white));
          c.canvas
              .drawRect(win, c.fill(c.window(i++, const Color(0xFF3B4A55))));
        }
      }
      c.canvas.drawRect(l.r(x - 0.03, 0, x + 0.03, 0.1),
          c.fill(c.shade(const Color(0xFF2A2522))));
    }
    // A brick bridge in front with railings and two bikes.
    final brick = c.flood(const Color(0xFF8E4A34));
    c.canvas.drawRect(l.r(-0.5, 0, 0.5, 0.06), c.fill(brick));
    final rail =
        _stroke(c.shade(const Color(0xFF2F3E4A)), math.max(1, l.s(0.008)));
    c.canvas.drawLine(l.o(-0.5, 0.1), l.o(0.5, 0.1), rail);
    for (var x = -0.5; x <= 0.5; x += 0.1) {
      c.canvas.drawLine(l.o(x, 0.06), l.o(x, 0.1), rail);
    }
    for (final x in [-0.22, 0.12]) {
      final bike =
          _stroke(c.shade(const Color(0xFF1E2228)), math.max(1, l.s(0.007)));
      c.canvas.drawCircle(l.o(x, 0.09), l.s(0.028), bike);
      c.canvas.drawCircle(l.o(x + 0.08, 0.09), l.s(0.028), bike);
      c.canvas.drawLine(l.o(x, 0.09), l.o(x + 0.04, 0.12), bike);
      c.canvas.drawLine(l.o(x + 0.04, 0.12), l.o(x + 0.08, 0.09), bike);
    }
  }
}

// --- Barcelona: the Sagrada Família ------------------------------------------

class _Barcelona extends _Landmark {
  const _Barcelona();

  @override
  double get height => 0.74;
  @override
  double get aspect => 0.8;
  @override
  _Ground get ground => _Ground.square;
  @override
  _Houses get houses => const _Houses(
      _Roof.flat,
      [
        Color(0xFFEAD6B8),
        Color(0xFFE3C29A),
        Color(0xFFF0E0C8),
        Color(0xFFD8B48C)
      ],
      Color(0xFF9C6B4E));
  @override
  _Vehicle? get vehicle => const _Vehicle(_VehicleKind.bus, Color(0xFFD8262E));

  void _tower(_Ctx c, _L l, double x, double y0, double top, double w,
      Color stone, Color holes) {
    final a = l.o(x - w / 2, y0), b = l.o(x + w / 2, y0);
    final p = Path()
      ..moveTo(a.dx, a.dy)
      ..cubicTo(
          l.o(x - w / 2, top - 0.2).dx,
          l.o(x - w / 2, top - 0.2).dy,
          l.o(x - w * 0.2, top - 0.05).dx,
          l.o(x - w * 0.2, top - 0.05).dy,
          l.o(x, top).dx,
          l.o(x, top).dy)
      ..cubicTo(
          l.o(x + w * 0.2, top - 0.05).dx,
          l.o(x + w * 0.2, top - 0.05).dy,
          l.o(x + w / 2, top - 0.2).dx,
          l.o(x + w / 2, top - 0.2).dy,
          b.dx,
          b.dy)
      ..close();
    c.canvas.drawPath(p, c.fill(stone));
    for (var y = y0 + 0.06; y < top - 0.12; y += 0.05) {
      c.canvas.drawCircle(l.o(x, y), l.s(0.012), c.fill(holes));
    }
    // The coloured mosaic tip.
    c.canvas.drawCircle(
        l.o(x, top), l.s(0.022), c.fill(c.flood(const Color(0xFFE0B64A))));
    c.canvas.drawCircle(
        l.o(x, top), l.s(0.011), c.fill(c.flood(const Color(0xFFC8382F))));
  }

  @override
  void paint(_Ctx c, _L l) {
    final stone = c.flood(const Color(0xFFC9B79A));
    final dark = c.flood(const Color(0xFFA8957A));
    final holes = c.night ? _Ctx.lamp : c.shade(const Color(0xFF6E604E));
    // The tall middle tower behind, with its star.
    _tower(c, l, 0, 0.3, 1.0, 0.16, dark, holes);
    c.canvas.drawCircle(l.o(0, 1.02), l.s(0.025),
        c.fill(c.night ? const Color(0xFFFFF6D8) : const Color(0xFFF4F1EA)));
    // The facade and its four towers.
    c.canvas.drawRect(l.r(-0.34, 0, 0.34, 0.36), c.fill(stone));
    for (var x = -0.32; x < 0.33; x += 0.04) {
      c.canvas.drawRect(l.r(x, 0.3, x + 0.012, 0.36), c.fill(dark));
    }
    for (final x in [-0.2, 0, 0.2]) {
      _arch(
          c, l, x - 0.06, 0, x + 0.06, 0.24, c.shade(const Color(0xFF5E5042)));
    }
    for (final (x, top) in const [
      (-0.24, 0.82),
      (-0.08, 0.92),
      (0.08, 0.92),
      (0.24, 0.82)
    ]) {
      _tower(c, l, x, 0.3, top, 0.11, stone, holes);
    }
    // A building crane, as there always is.
    final crane =
        _stroke(c.shade(const Color(0xFFE0B64A)), math.max(1, l.s(0.01)));
    c.canvas.drawLine(l.o(0.48, 0), l.o(0.48, 0.95), crane);
    c.canvas.drawLine(l.o(0.3, 0.92), l.o(0.72, 0.92), crane);
    c.canvas.drawLine(
        l.o(0.62, 0.92),
        l.o(0.62, 0.92 - 0.1 - 0.05 * math.sin(c.t * 0.5)),
        _stroke(c.shade(const Color(0xFF2F3E4A)), 1));
  }
}

// --- Madrid: the Puerta de Alcalá --------------------------------------------

class _Madrid extends _Landmark {
  const _Madrid();

  @override
  double get height => 0.46;
  @override
  double get aspect => 1.7;
  @override
  (double, double) get clear => (0.92, 0.92);
  @override
  _Ground get ground => _Ground.square;
  @override
  _Houses get houses => const _Houses(
      _Roof.mansard,
      [Color(0xFFE9D9C0), Color(0xFFF0E2CC), Color(0xFFE2C9A8)],
      Color(0xFF59606A));
  @override
  _Vehicle? get vehicle => const _Vehicle(_VehicleKind.bus, Color(0xFF1E5AA8));

  @override
  void paintFar(_Ctx c, Size size, double horizon) {
    // The Metrópolis building's dome with its winged statue.
    final h = size.height, x = size.width * 0.12;
    final col = _farDark(c);
    c.canvas.drawRect(
        Rect.fromLTRB(x - h * 0.05, horizon - h * 0.28, x + h * 0.05, horizon),
        c.fill(col));
    c.canvas.drawArc(
        Rect.fromCenter(
            center: Offset(x, horizon - h * 0.28),
            width: h * 0.1,
            height: h * 0.1),
        math.pi,
        math.pi,
        true,
        c.fill(col));
    c.canvas.drawCircle(Offset(x, horizon - h * 0.36), h * 0.014,
        c.fill(c.flood(const Color(0xFFD9A93E))));
  }

  @override
  void paint(_Ctx c, _L l) {
    final stone = c.flood(const Color(0xFFE8DCC6));
    final dark = c.flood(const Color(0xFFC9B99C));
    final open = c.shade(const Color(0xFF8DA5B2)).withValues(alpha: 0.0);
    final body = Path.combine(
      PathOperation.difference,
      Path()..addRect(l.r(-0.8, 0, 0.8, 0.62)),
      Path()
        ..addRRect(RRect.fromRectAndCorners(l.r(-0.08, 0, 0.08, 0.46),
            topLeft: Radius.circular(l.s(0.08)),
            topRight: Radius.circular(l.s(0.08))))
        ..addRRect(RRect.fromRectAndCorners(l.r(-0.36, 0, -0.2, 0.42),
            topLeft: Radius.circular(l.s(0.08)),
            topRight: Radius.circular(l.s(0.08))))
        ..addRRect(RRect.fromRectAndCorners(l.r(0.2, 0, 0.36, 0.42),
            topLeft: Radius.circular(l.s(0.08)),
            topRight: Radius.circular(l.s(0.08))))
        ..addRect(l.r(-0.66, 0, -0.52, 0.32))
        ..addRect(l.r(0.52, 0, 0.66, 0.32)),
    );
    c.canvas.drawPath(body, c.fill(stone));
    c.canvas.drawRect(l.r(-0.8, 0, 0.8, 0.62), c.fill(open));
    for (final x in [-0.74, -0.46, -0.14, 0.12, 0.42, 0.7]) {
      c.canvas.drawRect(l.r(x, 0.04, x + 0.04, 0.6), c.fill(dark));
    }
    for (final x in [-0.59, 0.59]) {
      c.canvas.drawPath(
          l.poly([(x - 0.1, 0.4), (x, 0.47), (x + 0.1, 0.4)]), c.fill(dark));
    }
    c.canvas.drawRect(l.r(-0.83, 0.62, 0.83, 0.7), c.fill(dark));
    c.canvas.drawRect(l.r(-0.3, 0.7, 0.3, 0.84), c.fill(stone));
    // The crest with the coat of arms and the figures.
    final sculpture = c.flood(const Color(0xFF8A8270));
    c.canvas.drawOval(
        Rect.fromCenter(
            center: l.o(0, 0.92), width: l.s(0.16), height: l.s(0.2)),
        c.fill(sculpture));
    c.canvas.drawCircle(l.o(0, 1.04), l.s(0.035), c.fill(sculpture));
    for (final x in [-0.17, 0.17]) {
      c.canvas.drawOval(
          Rect.fromCenter(
              center: l.o(x, 0.88), width: l.s(0.08), height: l.s(0.1)),
          c.fill(sculpture));
      c.canvas.drawCircle(l.o(x, 0.95), l.s(0.022), c.fill(sculpture));
    }
    for (final x in [-0.6, 0.6]) {
      c.canvas.drawOval(
          Rect.fromCenter(
              center: l.o(x, 0.76), width: l.s(0.12), height: l.s(0.1)),
          c.fill(sculpture));
    }
  }
}

// --- Lisbon: Belém Tower, the red bridge behind ------------------------------

class _Lisbon extends _Landmark {
  const _Lisbon();

  @override
  double get height => 0.6;
  @override
  double get aspect => 1.0;
  @override
  double get wideX => 0.45;
  @override
  _Ground get ground => _Ground.water;
  @override
  _Houses get houses => const _Houses(
      _Roof.low,
      [
        Color(0xFFF2C14E),
        Color(0xFFE88E6B),
        Color(0xFFF6E7D0),
        Color(0xFF8FB8DE),
        Color(0xFFE9A6A1),
      ],
      Color(0xFFB8552E));

  @override
  void paintFar(_Ctx c, Size size, double horizon) {
    // The 25 de Abril bridge in red, far on the right.
    final w = size.width, h = size.height;
    final red = Color.lerp(const Color(0xFFC0392B), c.sky.far, 0.45)!;
    final deck = horizon - h * 0.12;
    final p = _stroke(red, math.max(1.2, h * 0.012));
    c.canvas.drawLine(Offset(w * 0.6, deck), Offset(w, deck), p);
    for (final x in [0.72, 0.95]) {
      c.canvas.drawLine(
          Offset(w * x, horizon), Offset(w * x, horizon - h * 0.4), p);
    }
    final cable = _stroke(red, math.max(0.8, h * 0.005));
    c.canvas.drawPath(
        Path()
          ..moveTo(w * 0.72, horizon - h * 0.4)
          ..quadraticBezierTo(
              w * 0.835, deck + h * 0.06, w * 0.95, horizon - h * 0.4),
        cable);
    c.canvas.drawPath(
        Path()
          ..moveTo(w * 0.6, deck)
          ..quadraticBezierTo(
              w * 0.66, deck - h * 0.05, w * 0.72, horizon - h * 0.4),
        cable);
  }

  void _turret(
      _Ctx c, _L l, double x, double y, double s, Color stone, Color cap) {
    c.canvas.drawRect(
        l.r(x - 0.03 * s, y, x + 0.03 * s, y + 0.1 * s), c.fill(stone));
    _dome(c, l, x, y + 0.1 * s, 0.035 * s, 0.05 * s, cap);
  }

  void _merlons(_Ctx c, _L l, double x0, double x1, double y, Color stone) {
    for (var x = x0; x < x1 - 0.02; x += 0.06) {
      _arch(c, l, x, y, x + 0.035, y + 0.05, stone);
    }
  }

  @override
  void paint(_Ctx c, _L l) {
    final stone = c.flood(const Color(0xFFECE3CF));
    final dark = c.flood(const Color(0xFFCFC3A8));
    final cap = c.flood(const Color(0xFFD8CDB4));
    final open = c.night ? _Ctx.lamp : c.shade(const Color(0xFF6E6658));
    // The bastion.
    c.canvas.drawRect(l.r(-0.46, 0, 0.46, 0.28), c.fill(stone));
    c.canvas.drawRect(l.r(-0.46, 0, 0.46, 0.04), c.fill(dark));
    _merlons(c, l, -0.44, 0.46, 0.28, stone);
    for (var x = -0.36; x < 0.4; x += 0.12) {
      _arch(c, l, x, 0.1, x + 0.04, 0.2, open);
    }
    for (final x in [-0.46, 0.46]) {
      _turret(c, l, x, 0.22, 1, stone, cap);
    }
    // The tower.
    c.canvas.drawRect(l.r(-0.17, 0.28, 0.17, 0.88), c.fill(stone));
    c.canvas.drawRect(l.r(0.1, 0.28, 0.17, 0.88), c.fill(dark));
    c.canvas.drawRect(l.r(-0.2, 0.48, 0.2, 0.5), c.fill(dark));
    for (final x in [-0.12, -0.04, 0.04]) {
      _arch(c, l, x, 0.5, x + 0.06, 0.6, open);
    }
    _arch(c, l, -0.03, 0.68, 0.03, 0.78, open);
    _merlons(c, l, -0.16, 0.17, 0.88, stone);
    for (final x in [-0.17, 0.17]) {
      _turret(c, l, x, 0.8, 0.9, stone, cap);
    }
    c.canvas.drawRect(l.r(-0.08, 0.88, 0.08, 0.95), c.fill(stone));
    _merlons(c, l, -0.08, 0.09, 0.95, stone);
  }
}

// --- Milan: the Duomo ----------------------------------------------------------

class _Milan extends _Landmark {
  const _Milan();

  @override
  double get height => 0.66;
  @override
  double get aspect => 1.3;
  @override
  _Ground get ground => _Ground.square;
  @override
  _Houses get houses => const _Houses(
      _Roof.flat,
      [Color(0xFFE6C79A), Color(0xFFD9A877), Color(0xFFEED6B0)],
      Color(0xFF8C5A44));
  @override
  _Vehicle? get vehicle => const _Vehicle(_VehicleKind.tram, Color(0xFFF08A24));

  @override
  void paint(_Ctx c, _L l) {
    final marble = c.flood(const Color(0xFFF1ECE2));
    final shade = c.flood(const Color(0xFFD6CFC2));
    final open = c.night ? _Ctx.lamp : c.shade(const Color(0xFF7A7468));
    // Forest of spires on the roof behind.
    for (var x = -0.5; x <= 0.51; x += 0.07) {
      c.canvas.drawRect(
          l.r(x - 0.008, 0.5, x + 0.008, 0.66 + (x * 7).abs() % 0.06),
          c.fill(shade));
    }
    // The central spire with the golden Madonnina.
    c.canvas.drawRect(l.r(-0.05, 0.55, 0.05, 0.78), c.fill(shade));
    _spire(c, l, 0, 0.78, 0.98, 0.06, shade);
    c.canvas
        .drawCircle(l.o(0, 1.0), l.s(0.02), c.fill(const Color(0xFFE0B64A)));
    // The facade with its stepped gable.
    c.canvas.drawRect(l.r(-0.6, 0, 0.6, 0.48), c.fill(marble));
    c.canvas.drawPath(
        l.poly(const [
          (-0.42, 0.48),
          (-0.2, 0.6),
          (0, 0.66),
          (0.2, 0.6),
          (0.42, 0.48)
        ]),
        c.fill(marble));
    for (final x in [-0.6, -0.42, -0.21, 0.21, 0.42, 0.6]) {
      c.canvas.drawRect(l.r(x - 0.018, 0, x + 0.018, 0.56), c.fill(shade));
      _spire(c, l, x, 0.56, 0.68 + (x.abs() < 0.3 ? 0.06 : 0), 0.04, shade);
      c.canvas.drawCircle(
          l.o(x, 0.69 + (x.abs() < 0.3 ? 0.06 : 0)), l.s(0.008), c.fill(shade));
    }
    for (final x in const [-0.51, -0.31, 0.0, 0.31, 0.51]) {
      final w = x == 0 ? 0.07 : 0.05;
      c.canvas.drawRect(l.r(x - w, 0, x + w, x == 0 ? 0.18 : 0.14),
          c.fill(c.shade(const Color(0xFF4A453E))));
      _spire(c, l, x, x == 0 ? 0.18 : 0.14, x == 0 ? 0.26 : 0.2, w * 2, shade);
      _arch(c, l, x - 0.03, 0.27, x + 0.03, 0.42, open);
    }
  }
}

// --- Prague: the Charles Bridge tower, the castle behind --------------------

class _Prague extends _Landmark {
  const _Prague();

  @override
  double get height => 0.62;
  @override
  double get aspect => 1.2;
  @override
  (double, double) get clear => (1.2, 0.2);
  @override
  double get wideX => 0.68;
  @override
  bool get trees => false;
  @override
  _Ground get ground => _Ground.water;
  @override
  _Houses get houses => const _Houses(
      _Roof.gable,
      [
        Color(0xFFF0E2C0),
        Color(0xFFE9CFA5),
        Color(0xFFD9E0C8),
        Color(0xFFF2D5C4)
      ],
      Color(0xFFB4502F));

  @override
  void paintFar(_Ctx c, Size size, double horizon) {
    // The castle hill with St Vitus Cathedral.
    final w = size.width, h = size.height;
    final col = _farDark(c);
    final hill = Path()
      ..moveTo(0, horizon)
      ..lineTo(0, horizon - h * 0.2)
      ..quadraticBezierTo(
          w * 0.25, horizon - h * 0.3, w * 0.55, horizon - h * 0.18)
      ..lineTo(w * 0.55, horizon)
      ..close();
    c.canvas.drawPath(hill, c.fill(Color.lerp(c.sky.far, Colors.black, 0.05)!));
    c.canvas.drawRect(
        Rect.fromLTRB(
            w * 0.04, horizon - h * 0.33, w * 0.4, horizon - h * 0.24),
        c.fill(col));
    for (final (x, top) in [(0.22, 0.52), (0.27, 0.48), (0.33, 0.44)]) {
      c.canvas.drawPath(
          Path()
            ..moveTo(w * x - h * 0.015, horizon - h * 0.3)
            ..lineTo(w * x, horizon - h * top)
            ..lineTo(w * x + h * 0.015, horizon - h * 0.3)
            ..close(),
          c.fill(col));
    }
    if (!c.day) {
      for (var x = 0.06; x < 0.4; x += 0.025) {
        c.canvas.drawRect(
            Rect.fromLTWH(w * x, horizon - h * 0.3, h * 0.01, h * 0.015),
            c.fill(_Ctx.lamp.withValues(alpha: 0.8)));
      }
    }
  }

  @override
  void paint(_Ctx c, _L l) {
    final stone = c.flood(const Color(0xFF7A6E5F));
    final dark = c.flood(const Color(0xFF5E554A));
    final roof = c.shade(const Color(0xFF2F3438));
    // The bridge with its statues, off to the left.
    c.canvas.drawRect(l.r(-1.4, 0, -0.12, 0.1), c.fill(stone));
    c.canvas.drawRect(l.r(-1.4, 0.1, -0.12, 0.13), c.fill(dark));
    for (var x = -1.3; x < -0.2; x += 0.16) {
      c.canvas.drawRect(l.r(x - 0.012, 0.13, x + 0.012, 0.22), c.fill(dark));
      c.canvas.drawCircle(l.o(x, 0.235), l.s(0.016), c.fill(dark));
    }
    for (var x = -1.3; x < -0.2; x += 0.08) {
      c.canvas.drawCircle(l.o(x, 0.16), l.s(0.006),
          c.fill(c.night ? _Ctx.lamp : Colors.transparent));
    }
    // The Old Town Bridge Tower.
    c.canvas.drawRect(l.r(-0.14, 0, 0.14, 0.62), c.fill(stone));
    c.canvas.drawRect(l.r(0.08, 0, 0.14, 0.62), c.fill(dark));
    _arch(c, l, -0.07, 0, 0.07, 0.22, c.shade(const Color(0xFF2E2A26)));
    for (final y in [0.32, 0.46]) {
      c.canvas.drawRect(l.r(-0.14, y, 0.14, y + 0.015), c.fill(dark));
    }
    for (final x in [-0.05, 0.03]) {
      _arch(c, l, x, 0.36, x + 0.03, 0.44,
          c.night ? _Ctx.lamp : c.shade(const Color(0xFF3B352E)));
    }
    c.canvas.drawPath(
        l.poly(const [(-0.16, 0.62), (0, 1.0), (0.16, 0.62)]), c.fill(roof));
    for (final x in [-0.16, 0.16]) {
      c.canvas.drawRect(l.r(x - 0.02, 0.6, x + 0.02, 0.68), c.fill(stone));
      _spire(c, l, x, 0.68, 0.82, 0.05, roof);
    }
    c.canvas
        .drawCircle(l.o(0, 1.01), l.s(0.012), c.fill(const Color(0xFFE0B64A)));
  }
}

// --- Copenhagen: Nyhavn's coloured houses and tall ships ----------------------

class _Copenhagen extends _Landmark {
  const _Copenhagen();

  @override
  double get height => 0.5;
  @override
  double get aspect => 1.7;
  @override
  (double, double) get clear => (0.9, 0.9);
  @override
  bool get trees => false;
  @override
  _Ground get ground => _Ground.water;
  @override
  _Houses get houses => const _Houses(
      _Roof.gable,
      [
        Color(0xFFE8B931),
        Color(0xFFC8442E),
        Color(0xFF3E7CB1),
        Color(0xFFE7792B)
      ],
      Color(0xFF3D3A3C));

  @override
  void paint(_Ctx c, _L l) {
    const fronts = [
      (-0.75, 0.62, Color(0xFFE8B931)),
      (-0.5, 0.74, Color(0xFFC8442E)),
      (-0.25, 0.66, Color(0xFF3E7CB1)),
      (0.0, 0.78, Color(0xFFE7792B)),
      (0.25, 0.64, Color(0xFFF2E4C9)),
      (0.5, 0.72, Color(0xFFB0463A)),
      (0.75, 0.6, Color(0xFF5E9E8B)),
    ];
    var i = 0;
    for (final (x, top, color) in fronts) {
      const hw = 0.125;
      c.canvas.drawRect(l.r(x - hw, 0, x + hw, top), c.fill(c.flood(color)));
      c.canvas.drawPath(l.poly([(x - hw, top), (x, top + 0.1), (x + hw, top)]),
          c.fill(c.shade(const Color(0xFF7A3A2C))));
      for (var y = 0.08; y < top - 0.06; y += 0.12) {
        for (final dx in [-0.08, -0.015, 0.05]) {
          final win = l.r(x + dx, y, x + dx + 0.04, y + 0.07);
          c.canvas
              .drawRect(win.inflate(l.s(0.005)), c.fill(c.shade(Colors.white)));
          c.canvas
              .drawRect(win, c.fill(c.window(i++, const Color(0xFF3B4A55))));
        }
      }
    }
    // Two old ships rocking in the canal.
    for (final (x, ph) in const [(-0.45, 0.0), (0.4, 1.7)]) {
      final rock = math.sin(c.t * 1.1 + ph) * 0.03;
      c.canvas.save();
      final pivot = l.o(x, 0);
      c.canvas.translate(pivot.dx, pivot.dy);
      c.canvas.rotate(rock);
      c.canvas.translate(-pivot.dx, -pivot.dy);
      c.canvas.drawPath(
          l.poly([
            (x - 0.22, 0.08),
            (x + 0.24, 0.08),
            (x + 0.18, -0.02),
            (x - 0.18, -0.02)
          ]),
          c.fill(c.shade(const Color(0xFF5A3A28))));
      c.canvas.drawRect(l.r(x - 0.2, 0.06, x + 0.22, 0.08),
          c.fill(c.shade(const Color(0xFFF4EFE6))));
      final mast =
          _stroke(c.shade(const Color(0xFF4A3426)), math.max(1, l.s(0.012)));
      for (final (mx, mh) in [(x - 0.06, 0.82), (x + 0.1, 0.68)]) {
        c.canvas.drawLine(l.o(mx, 0.08), l.o(mx, mh), mast);
        c.canvas.drawLine(
            l.o(mx - 0.08, mh - 0.18),
            l.o(mx + 0.08, mh - 0.18),
            _stroke(
                c.shade(const Color(0xFF4A3426)), math.max(0.8, l.s(0.008))));
      }
      c.canvas.drawLine(l.o(x - 0.06, 0.82), l.o(x + 0.26, 0.1),
          _stroke(c.shade(const Color(0xFF4A3426)), math.max(0.6, l.s(0.004))));
      c.canvas.drawPath(
          l.poly([(x - 0.06, 0.82), (x - 0.03, 0.8), (x - 0.06, 0.77)]),
          c.fill(c.flood(const Color(0xFFC8102E))));
      c.canvas.restore();
    }
  }
}

// --- Istanbul: Hagia Sophia on the Bosphorus ---------------------------------

class _Istanbul extends _Landmark {
  const _Istanbul();

  @override
  double get height => 0.62;
  @override
  double get aspect => 1.9;
  @override
  (double, double) get clear => (1.0, 1.0);
  @override
  double get wideX => 0.55;
  @override
  _Ground get ground => _Ground.water;
  @override
  _Houses get houses => const _Houses(
      _Roof.low,
      [Color(0xFFE8D3B8), Color(0xFFD8B79A), Color(0xFFF0E0CC)],
      Color(0xFFB8552E));

  @override
  void paintFar(_Ctx c, Size size, double horizon) {
    // Galata Tower far on the right.
    final h = size.height, x = size.width * 0.92;
    final col = _farDark(c);
    c.canvas.drawRect(
        Rect.fromLTRB(
            x - h * 0.035, horizon - h * 0.36, x + h * 0.035, horizon),
        c.fill(col));
    c.canvas.drawPath(
        Path()
          ..moveTo(x - h * 0.045, horizon - h * 0.36)
          ..lineTo(x, horizon - h * 0.48)
          ..lineTo(x + h * 0.045, horizon - h * 0.36)
          ..close(),
        c.fill(col));
  }

  @override
  void paint(_Ctx c, _L l) {
    final wall = c.flood(const Color(0xFFD99A7E));
    final dark = c.flood(const Color(0xFFBF7F64));
    final lead = c.flood(const Color(0xFF7B8790));
    // Minarets.
    for (final (x, top) in const [
      (-0.9, 0.92),
      (-0.74, 0.86),
      (0.74, 0.86),
      (0.9, 0.92)
    ]) {
      c.canvas.drawRect(l.r(x - 0.02, 0, x + 0.02, top - 0.1),
          c.fill(c.flood(const Color(0xFFEFE6D8))));
      c.canvas.drawRect(l.r(x - 0.032, top * 0.6, x + 0.032, top * 0.6 + 0.025),
          c.fill(c.flood(const Color(0xFFEFE6D8))));
      _spire(c, l, x, top - 0.1, top + 0.05, 0.05, lead);
    }
    // The building, half domes and the great dome.
    c.canvas.drawRect(l.r(-0.62, 0, 0.62, 0.44), c.fill(wall));
    for (final x in [-0.62, -0.4, 0.38, 0.6]) {
      c.canvas.drawRect(l.r(x, 0, x + 0.03, 0.46), c.fill(dark));
    }
    _dome(c, l, -0.3, 0.44, 0.2, 0.12, lead);
    _dome(c, l, 0.3, 0.44, 0.2, 0.12, lead);
    c.canvas.drawRect(l.r(-0.34, 0.44, 0.34, 0.58), c.fill(wall));
    for (var x = -0.3; x < 0.3; x += 0.06) {
      _arch(c, l, x, 0.49, x + 0.025, 0.55,
          c.night ? _Ctx.lamp : c.shade(const Color(0xFF6E4A3C)));
    }
    _dome(c, l, 0, 0.58, 0.32, 0.22, lead);
    c.canvas.drawLine(l.o(0, 0.8), l.o(0, 0.88),
        _stroke(const Color(0xFFE0B64A), math.max(1, l.s(0.012))));
    for (var x = -0.55; x < 0.55; x += 0.08) {
      _arch(
          c,
          l,
          x,
          0.12,
          x + 0.035,
          0.24,
          c.night
              ? _Ctx.lamp.withValues(alpha: 0.8)
              : c.shade(const Color(0xFF8A5A46)));
    }
  }
}

// --- Athens: the Parthenon on the Acropolis ----------------------------------

class _Athens extends _Landmark {
  const _Athens();

  @override
  double get height => 0.58;
  @override
  double get aspect => 2.1;
  @override
  (double, double) get clear => (1.05, 1.05);
  @override
  double get wideX => 0.55;
  @override
  bool get trees => false;
  @override
  _Ground get ground => _Ground.square;
  @override
  _Houses get houses => const _Houses(
      _Roof.low,
      [Color(0xFFF4F1EA), Color(0xFFEFE8DA), Color(0xFFF7F3EC)],
      Color(0xFFB8552E));
  @override
  _Vehicle? get vehicle =>
      const _Vehicle(_VehicleKind.scooter, Color(0xFFE4572E));

  @override
  void paint(_Ctx c, _L l) {
    final rock = c.shade(const Color(0xFFC9A77E));
    final rockDark = c.shade(const Color(0xFFA9865E));
    c.canvas.drawPath(
        l.poly(const [
          (-1.05, 0),
          (-0.85, 0.22),
          (-0.6, 0.4),
          (-0.5, 0.44),
          (0.55, 0.45),
          (0.7, 0.36),
          (0.85, 0.22),
          (1.05, 0),
        ]),
        c.fill(rock));
    c.canvas.drawPath(
        l.poly(const [
          (-0.6, 0.4),
          (-0.3, 0.3),
          (0.2, 0.33),
          (0.55, 0.45),
          (-0.5, 0.44)
        ]),
        c.fill(rockDark));
    // Olive bushes on the slope.
    for (final (x, y) in const [
      (-0.8, 0.12),
      (-0.62, 0.2),
      (0.7, 0.18),
      (0.85, 0.08)
    ]) {
      c.canvas.drawCircle(l.o(x, y + 0.04), l.s(0.05),
          c.fill(c.shade(const Color(0xFF7D8F5C))));
    }
    // The Parthenon.
    final marble = c.flood(const Color(0xFFEFE6D2));
    final shade = c.flood(const Color(0xFFD8CCB2));
    c.canvas.drawRect(l.r(-0.48, 0.45, 0.48, 0.5), c.fill(shade));
    for (var k = 0; k < 8; k++) {
      final x = -0.42 + k * 0.12;
      c.canvas.drawRect(l.r(x - 0.022, 0.5, x + 0.022, 0.7), c.fill(marble));
    }
    c.canvas.drawRect(l.r(-0.48, 0.7, 0.48, 0.76), c.fill(marble));
    c.canvas.drawRect(l.r(-0.48, 0.72, 0.48, 0.735), c.fill(shade));
    c.canvas.drawPath(
        l.poly(const [(-0.48, 0.76), (0, 0.85), (0.48, 0.76)]), c.fill(marble));
    c.canvas.drawPath(
        l.poly(const [(-0.4, 0.765), (0, 0.83), (0.4, 0.765)]), c.fill(shade));
  }
}

// --- New York: the Empire State and Chrysler, Liberty far left --------------

class _NewYork extends _Landmark {
  const _NewYork();

  @override
  double get height => 0.8;
  @override
  double get aspect => 1.1;
  @override
  (double, double) get clear => (0.72, 0.48);
  @override
  bool get trees => false;
  @override
  _Ground get ground => _Ground.water;
  @override
  _Houses get houses => const _Houses(
      _Roof.flat,
      [Color(0xFF9C5B45), Color(0xFFB07656), Color(0xFF8A6A5A)],
      Color(0xFF3E3A3A));

  @override
  void paintFar(_Ctx c, Size size, double horizon) {
    // The Statue of Liberty on her island.
    final h = size.height, x = size.width * 0.1;
    final green = Color.lerp(const Color(0xFF7FB5A2), c.sky.far, 0.35)!;
    c.canvas.drawRect(
        Rect.fromLTRB(x - h * 0.03, horizon - h * 0.12, x + h * 0.03, horizon),
        c.fill(_farDark(c)));
    c.canvas.drawPath(
        Path()
          ..moveTo(x - h * 0.025, horizon - h * 0.12)
          ..lineTo(x - h * 0.012, horizon - h * 0.3)
          ..lineTo(x + h * 0.012, horizon - h * 0.3)
          ..lineTo(x + h * 0.025, horizon - h * 0.12)
          ..close(),
        c.fill(green));
    c.canvas
        .drawCircle(Offset(x, horizon - h * 0.315), h * 0.014, c.fill(green));
    c.canvas.drawLine(
        Offset(x + h * 0.01, horizon - h * 0.27),
        Offset(x + h * 0.03, horizon - h * 0.38),
        _stroke(green, math.max(1, h * 0.008)));
    final flame = 0.8 + 0.2 * math.sin(c.t * 6);
    c.canvas.drawCircle(Offset(x + h * 0.03, horizon - h * 0.39),
        h * 0.01 * flame, c.fill(c.day ? const Color(0xFFE0B64A) : _Ctx.lamp));
  }

  @override
  void paint(_Ctx c, _L l) {
    final stone = c.flood(const Color(0xFFB9B4A8));
    final stripe = c.flood(const Color(0xFF9C978C));
    final glass = c.shade(const Color(0xFF7D93A6));
    // Neighbours.
    c.canvas.drawRect(l.r(-0.66, 0, -0.48, 0.38), c.fill(glass));
    _windows(
        c, l, -0.64, 0.03, -0.5, 0.36, 0.035, 0.04, const Color(0xFF5E7388));
    c.canvas.drawRect(
        l.r(-0.44, 0, -0.24, 0.54), c.fill(c.shade(const Color(0xFF8C98A3))));
    _windows(
        c, l, -0.42, 0.03, -0.26, 0.52, 0.04, 0.045, const Color(0xFF66737F),
        seed: 7);
    // The Chrysler Building with its crown.
    final silver = c.flood(const Color(0xFFD8DDE2));
    c.canvas.drawRect(
        l.r(0.26, 0, 0.4, 0.6), c.fill(c.flood(const Color(0xFFA9A49A))));
    _windows(
        c, l, 0.28, 0.03, 0.38, 0.58, 0.035, 0.045, const Color(0xFF6E6A62),
        seed: 3);
    for (var k = 0; k < 4; k++) {
      final w = 0.07 - k * 0.014;
      _dome(c, l, 0.33, 0.6 + k * 0.05, w, 0.06, silver);
      _dome(c, l, 0.33, 0.6 + k * 0.05, w * 0.5, 0.03,
          c.night ? _Ctx.lamp : c.shade(const Color(0xFF5A5F66)));
    }
    _spire(c, l, 0.33, 0.78, 0.9, 0.02, silver);
    // The Empire State Building.
    for (final (x0, y0, x1, y1) in const [
      (-0.16, 0.0, 0.16, 0.45),
      (-0.12, 0.45, 0.12, 0.7),
      (-0.08, 0.7, 0.08, 0.82),
      (-0.05, 0.82, 0.05, 0.88),
    ]) {
      c.canvas.drawRect(l.r(x0, y0, x1, y1), c.fill(stone));
      for (var x = x0 + 0.02; x < x1 - 0.01; x += 0.03) {
        c.canvas.drawRect(l.r(x, y0 + 0.01, x + 0.01, y1 - 0.01),
            c.fill(c.night && (x * 50).floor().isEven ? _Ctx.lamp : stripe));
      }
    }
    final crown = c.night
        ? [
            const Color(0xFFE8403A),
            Colors.white,
            const Color(0xFF3A6FE8)
          ][(c.t / 4).floor() % 3]
        : stone;
    c.canvas.drawPath(l.poly(const [(-0.035, 0.88), (0, 0.94), (0.035, 0.88)]),
        c.fill(crown));
    c.canvas.drawLine(
        l.o(0, 0.94), l.o(0, 1.02), _stroke(stripe, math.max(1, l.s(0.008))));
  }
}

// --- San Francisco: the Golden Gate Bridge in the fog -----------------------

class _SanFrancisco extends _Landmark {
  const _SanFrancisco();

  @override
  double get height => 0.62;
  @override
  double get aspect => 2.4;
  @override
  (double, double) get clear => (9, 9);
  @override
  bool get trees => false;
  @override
  _Ground get ground => _Ground.water;
  @override
  _Houses get houses =>
      const _Houses(_Roof.gable, [Color(0xFFE9D3C0)], Color(0xFF6E5A5A));

  @override
  void paintFar(_Ctx c, Size size, double horizon) {
    // The Marin headlands.
    final w = size.width, h = size.height;
    final col =
        Color.lerp(c.sky.far, const Color(0xFF8E9A6A), c.day ? 0.35 : 0.1)!;
    c.canvas.drawPath(
        Path()
          ..moveTo(0, horizon)
          ..lineTo(0, horizon - h * 0.12)
          ..quadraticBezierTo(
              w * 0.2, horizon - h * 0.3, w * 0.45, horizon - h * 0.14)
          ..quadraticBezierTo(w * 0.7, horizon - h * 0.04, w, horizon - h * 0.2)
          ..lineTo(w, horizon)
          ..close(),
        c.fill(col));
  }

  @override
  void paint(_Ctx c, _L l) {
    final red = c.night
        ? Color.lerp(const Color(0xFFC0362C), const Color(0xFFE0A85A), 0.35)!
        : c.shade(const Color(0xFFC0362C));
    final dark = Color.lerp(red, Colors.black, 0.2)!;
    // Deck across everything.
    c.canvas.drawRect(l.r(-3, 0.2, 3, 0.26), c.fill(red));
    c.canvas.drawRect(l.r(-3, 0.18, 3, 0.2), c.fill(dark));
    final cable = _stroke(red, math.max(1, l.s(0.012)));
    final hanger =
        _stroke(red.withValues(alpha: 0.8), math.max(0.5, l.s(0.004)));
    Offset sag(
        double x0, double y0, double x1, double y1, double low, double f) {
      final a = l.o(x0, y0), b = l.o(x1, y1);
      final ctrl = l.o((x0 + x1) / 2, low);
      final p = (1 - f) * (1 - f);
      final q = 2 * (1 - f) * f;
      final r = f * f;
      return Offset(
          a.dx * p + ctrl.dx * q + b.dx * r, a.dy * p + ctrl.dy * q + b.dy * r);
    }

    for (final (x0, x1, low) in const [
      (-0.55, 0.55, -0.35),
      (-2.2, -0.55, 0.45),
      (0.55, 2.2, 0.45)
    ]) {
      final y0 = x0 < -1 ? 0.26 : 1.0;
      final y1 = x1 > 1 ? 0.26 : 1.0;
      final path = Path();
      for (var k = 0; k <= 40; k++) {
        final p = sag(x0, y0, x1, y1, low, k / 40);
        if (k == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
        if (k % 2 == 0) {
          c.canvas.drawLine(p, Offset(p.dx, l.o(0, 0.26).dy), hanger);
          if (c.night && k % 4 == 0) {
            c.canvas.drawCircle(p, l.s(0.008), c.fill(_Ctx.lamp));
          }
        }
      }
      c.canvas.drawPath(path, cable);
    }
    // The two towers.
    for (final x in [-0.55, 0.55]) {
      for (final dx in [-0.05, 0.03]) {
        c.canvas.drawRect(l.r(x + dx, 0, x + dx + 0.025, 1.02), c.fill(red));
      }
      for (final y in [0.36, 0.58, 0.8, 0.97]) {
        c.canvas.drawRect(l.r(x - 0.05, y, x + 0.055, y + 0.04), c.fill(red));
      }
    }
    // Fog drifting through.
    final fog = c.fill(Colors.white.withValues(alpha: c.night ? 0.08 : 0.35));
    final drift = (c.t * 0.02) % 1.0;
    for (final (y, off) in const [(0.5, 0.0), (0.72, 0.5)]) {
      final x = -1.8 + ((drift + off) % 1.0) * 3.6;
      c.canvas.drawRRect(
          RRect.fromRectAndRadius(
              l.r(x - 0.5, y, x + 0.5, y + 0.07), Radius.circular(l.s(0.035))),
          fog);
    }
  }
}

// --- Los Angeles: Griffith Observatory above the palms ----------------------

class _LosAngeles extends _Landmark {
  const _LosAngeles();

  @override
  double get height => 0.56;
  @override
  double get aspect => 2.2;
  @override
  (double, double) get clear => (1.15, 1.15);
  @override
  double get wideX => 0.55;
  @override
  bool get trees => false;
  @override
  _Ground get ground => _Ground.square;
  @override
  _Houses get houses => const _Houses(
      _Roof.low,
      [
        Color(0xFFF3E3D3),
        Color(0xFFF1C9B8),
        Color(0xFFEBDCC5),
        Color(0xFFD9E4E0)
      ],
      Color(0xFFC8693D));
  @override
  _Vehicle? get vehicle => const _Vehicle(_VehicleKind.bus, Color(0xFFE8772E));

  @override
  void paint(_Ctx c, _L l) {
    // The hill.
    c.canvas.drawPath(
        l.poly(const [
          (-1.15, 0),
          (-0.8, 0.2),
          (-0.45, 0.42),
          (-0.1, 0.5),
          (0.3, 0.5),
          (0.6, 0.38),
          (1.0, 0.18),
          (1.15, 0),
        ]),
        c.fill(c.shade(const Color(0xFFB79C6B))));
    for (final (x, y) in const [
      (-0.7, 0.18),
      (-0.4, 0.3),
      (0.5, 0.3),
      (0.8, 0.14),
      (0.1, 0.38)
    ]) {
      c.canvas.drawOval(
          Rect.fromCenter(
              center: l.o(x, y), width: l.s(0.14), height: l.s(0.06)),
          c.fill(c.shade(const Color(0xFF8A9563))));
    }
    // The observatory.
    final white = c.flood(const Color(0xFFF2EEE6));
    final copper = c.flood(const Color(0xFF6F8F86));
    c.canvas.drawRect(l.r(-0.4, 0.5, 0.4, 0.57), c.fill(white));
    c.canvas.drawRect(l.r(-0.16, 0.5, 0.16, 0.64), c.fill(white));
    for (var x = -0.12; x < 0.12; x += 0.05) {
      c.canvas.drawRect(l.r(x, 0.53, x + 0.02, 0.61),
          c.fill(c.night ? _Ctx.lamp : c.shade(const Color(0xFF9AA4A8))));
    }
    _dome(c, l, 0, 0.64, 0.13, 0.12, copper);
    for (final x in [-0.34, 0.34]) {
      c.canvas.drawRect(l.r(x - 0.06, 0.57, x + 0.06, 0.6), c.fill(white));
      _dome(c, l, x, 0.6, 0.055, 0.055, copper);
    }
    if (c.night) {
      // A searchlight from the hill.
      final top = l.o(0, 0.76);
      final a = -math.pi / 2 + 0.5 * math.sin(c.t * 0.4);
      final end = top + Offset(math.cos(a), math.sin(a)) * l.s(1.6);
      c.canvas.drawPath(
          Path()
            ..moveTo(top.dx, top.dy)
            ..lineTo(end.dx - l.s(0.06), end.dy)
            ..lineTo(end.dx + l.s(0.06), end.dy)
            ..close(),
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                const Color(0xFFFFF1C4).withValues(alpha: 0.35),
                const Color(0xFFFFF1C4).withValues(alpha: 0),
              ],
            ).createShader(Rect.fromPoints(top, end)));
    }
    _palm(c, l, -0.95, 0.95, 0.06);
    _palm(c, l, -0.78, 0.75, -0.04);
    _palm(c, l, 0.9, 0.9, -0.05);
  }
}

// --- Tokyo: Tokyo Tower, Mount Fuji behind, cherry trees --------------------

class _Tokyo extends _Landmark {
  const _Tokyo();

  @override
  double get height => 0.74;
  @override
  double get aspect => 0.48;
  @override
  (double, double) get clear => (0.5, 0.5);
  @override
  _Ground get ground => _Ground.square;
  @override
  _Houses get houses => const _Houses(
      _Roof.flat,
      [Color(0xFFE6E2DA), Color(0xFFD7D9DC), Color(0xFFEDE6DA)],
      Color(0xFF6B6F75));
  @override
  _Vehicle? get vehicle => const _Vehicle(_VehicleKind.bus, Color(0xFF3BAA6A));
  @override
  Color? treeColor(_Ctx c) => c.shade(const Color(0xFFF4B3C6));

  @override
  void paintFar(_Ctx c, Size size, double horizon) {
    final w = size.width, h = size.height;
    final x = w * 0.24, peak = horizon - h * 0.42;
    final rock =
        Color.lerp(c.sky.far, const Color(0xFF6C7FA8), c.day ? 0.35 : 0.1)!;
    c.canvas.drawPath(
        Path()
          ..moveTo(x - h * 0.7, horizon)
          ..quadraticBezierTo(x - h * 0.2, peak + h * 0.12, x - h * 0.07, peak)
          ..lineTo(x + h * 0.07, peak)
          ..quadraticBezierTo(
              x + h * 0.2, peak + h * 0.12, x + h * 0.7, horizon)
          ..close(),
        c.fill(rock));
    c.canvas.drawPath(
        Path()
          ..moveTo(x - h * 0.07, peak)
          ..lineTo(x + h * 0.07, peak)
          ..lineTo(x + h * 0.15, peak + h * 0.08)
          ..lineTo(x + h * 0.06, peak + h * 0.06)
          ..lineTo(x, peak + h * 0.09)
          ..lineTo(x - h * 0.07, peak + h * 0.06)
          ..lineTo(x - h * 0.15, peak + h * 0.08)
          ..close(),
        c.fill(Colors.white.withValues(alpha: c.night ? 0.35 : 0.95)));
  }

  @override
  void paint(_Ctx c, _L l) {
    final red =
        c.night ? const Color(0xFFFF8A3C) : c.shade(const Color(0xFFE2453A));
    final white =
        c.night ? const Color(0xFFFFD29A) : c.shade(const Color(0xFFF4F1EA));
    final half = [
      (0.0, 0.0),
      (-0.22, 0.0),
      (-0.13, 0.25),
      (-0.075, 0.45),
      (-0.04, 0.62),
      (-0.02, 0.8),
      (-0.008, 0.95),
    ];
    final outline = l.poly([
      ...half.skip(1),
      ...half.skip(1).toList().reversed.map((p) => (-p.$1, p.$2)),
    ]);
    final arch =
        l.poly(const [(-0.15, 0), (-0.07, 0.16), (0.07, 0.16), (0.15, 0)]);
    final body = Path.combine(PathOperation.difference, outline, arch);
    c.canvas.save();
    c.canvas.clipPath(body);
    var y = 0.0;
    var k = 0;
    while (y < 1.0) {
      final band = k.isEven ? 0.12 : 0.06;
      c.canvas.drawRect(
          l.r(-0.3, y, 0.3, y + band), c.fill(k.isEven ? red : white));
      y += band;
      k++;
    }
    final lines = _stroke(
        Colors.black.withValues(alpha: 0.15), math.max(0.5, l.s(0.004)));
    for (var x = -0.4; x < 0.4; x += 0.035) {
      c.canvas.drawLine(l.o(x, 0), l.o(x + 0.3, 1), lines);
      c.canvas.drawLine(l.o(x + 0.3, 0), l.o(x, 1), lines);
    }
    c.canvas.restore();
    c.canvas.drawRect(l.r(-0.1, 0.4, 0.1, 0.47), c.fill(white));
    c.canvas.drawRect(l.r(-0.045, 0.7, 0.045, 0.74), c.fill(white));
    c.canvas.drawLine(
        l.o(0, 0.95), l.o(0, 1.03), _stroke(red, math.max(1, l.s(0.01))));
  }
}

// --- Bangkok: Wat Arun on the Chao Phraya ------------------------------------

class _Bangkok extends _Landmark {
  const _Bangkok();

  @override
  double get height => 0.74;
  @override
  double get aspect => 1.3;
  @override
  _Ground get ground => _Ground.water;
  @override
  _Houses get houses => const _Houses(
      _Roof.low,
      [Color(0xFFEFE3CB), Color(0xFFE4D2B0), Color(0xFFF3E9D6)],
      Color(0xFFB8552E));
  @override
  Color? treeColor(_Ctx c) => c.shade(const Color(0xFF3F7F4A));

  void _prang(_Ctx c, _L l, double x, double base, double top, double w) {
    final stone = c.flood(const Color(0xFFF1ECE4));
    final shade = c.flood(const Color(0xFFD9CFC0));
    // Stepped terraces.
    for (var k = 0; k < 3; k++) {
      final ww = w * (1.6 - k * 0.25);
      final y0 = base + k * (top - base) * 0.1;
      c.canvas.drawRect(
          l.r(x - ww / 2, y0, x + ww / 2, y0 + (top - base) * 0.1),
          c.fill(k.isEven ? stone : shade));
    }
    final y0 = base + (top - base) * 0.3;
    final a = l.o(x - w / 2, y0), b = l.o(x + w / 2, y0);
    final p = Path()
      ..moveTo(a.dx, a.dy)
      ..cubicTo(
          l.o(x - w * 0.62, y0 + (top - y0) * 0.5).dx,
          l.o(x - w * 0.62, y0 + (top - y0) * 0.5).dy,
          l.o(x - w * 0.15, top - 0.08).dx,
          l.o(x - w * 0.15, top - 0.08).dy,
          l.o(x, top).dx,
          l.o(x, top).dy)
      ..cubicTo(
          l.o(x + w * 0.15, top - 0.08).dx,
          l.o(x + w * 0.15, top - 0.08).dy,
          l.o(x + w * 0.62, y0 + (top - y0) * 0.5).dx,
          l.o(x + w * 0.62, y0 + (top - y0) * 0.5).dy,
          b.dx,
          b.dy)
      ..close();
    c.canvas.drawPath(p, c.fill(stone));
    c.canvas.save();
    c.canvas.clipPath(p);
    const dots = [Color(0xFF3E7CB1), Color(0xFFE7792B), Color(0xFF5E9E8B)];
    var i = 0;
    for (var y = y0; y < top; y += 0.04) {
      c.canvas.drawRect(l.r(x - w, y, x + w, y + 0.008), c.fill(shade));
      for (var dx = -w / 2; dx < w / 2; dx += 0.035) {
        c.canvas.drawCircle(
            l.o(x + dx, y + 0.022), l.s(0.007), c.fill(c.shade(dots[i++ % 3])));
      }
    }
    c.canvas.restore();
    c.canvas.drawLine(l.o(x, top), l.o(x, top + 0.04),
        _stroke(const Color(0xFFE0B64A), math.max(1, l.s(0.008))));
  }

  @override
  void paint(_Ctx c, _L l) {
    _prang(c, l, -0.5, 0, 0.5, 0.12);
    _prang(c, l, 0.5, 0, 0.5, 0.12);
    _prang(c, l, -0.3, 0, 0.6, 0.13);
    _prang(c, l, 0.3, 0, 0.6, 0.13);
    _prang(c, l, 0, 0, 0.96, 0.22);
  }
}

// --- Dubai: Burj Khalifa and the fountain -----------------------------------

class _Dubai extends _Landmark {
  const _Dubai();

  @override
  double get height => 0.86;
  @override
  double get aspect => 0.5;
  @override
  (double, double) get clear => (0.56, 0.56);
  @override
  bool get trees => false;
  @override
  _Ground get ground => _Ground.water;
  @override
  _Houses get houses => const _Houses(
      _Roof.flat,
      [Color(0xFFE8DCC4), Color(0xFFD9CBB0), Color(0xFFF0E6D4)],
      Color(0xFFB9AA8C));

  @override
  void paintFar(_Ctx c, Size size, double horizon) {
    // Other towers of downtown, far behind.
    final w = size.width, h = size.height;
    final col = _farDark(c);
    for (final (x, top, bw) in const [
      (0.08, 0.42, 0.05),
      (0.16, 0.34, 0.04),
      (0.8, 0.38, 0.05),
      (0.9, 0.3, 0.045),
    ]) {
      c.canvas.drawRect(
          Rect.fromLTRB(w * x - h * bw, h * top, w * x + h * bw, horizon),
          c.fill(col));
    }
  }

  @override
  void paint(_Ctx c, _L l) {
    const left = [
      (-0.12, 0.0),
      (-0.12, 0.18),
      (-0.095, 0.18),
      (-0.095, 0.36),
      (-0.072, 0.36),
      (-0.072, 0.52),
      (-0.052, 0.52),
      (-0.052, 0.66),
      (-0.035, 0.66),
      (-0.035, 0.78),
      (-0.02, 0.78),
      (-0.02, 0.88),
    ];
    const right = [
      (0.012, 0.92),
      (0.012, 0.84),
      (0.028, 0.84),
      (0.028, 0.72),
      (0.044, 0.72),
      (0.044, 0.6),
      (0.062, 0.6),
      (0.062, 0.44),
      (0.084, 0.44),
      (0.084, 0.26),
      (0.11, 0.26),
      (0.11, 0.0),
    ];
    final body = l.poly([...left, (-0.006, 1.0), (0.004, 1.0), ...right]);
    final colors = switch (c.time) {
      SceneTime.day => [const Color(0xFFDDE5EC), const Color(0xFF8EA2B4)],
      SceneTime.sunset => [const Color(0xFFFFC4A0), const Color(0xFF8A6A8C)],
      SceneTime.night => [const Color(0xFF6C7BB0), const Color(0xFF2A3466)],
    };
    c.canvas.drawPath(
        body,
        Paint()
          ..shader =
              LinearGradient(colors: colors).createShader(body.getBounds()));
    c.canvas.drawLine(
        l.o(-0.003, 0),
        l.o(-0.003, 0.96),
        _stroke(
            Colors.white.withValues(alpha: 0.45), math.max(0.6, l.s(0.006))));
    if (c.night) {
      final rnd = math.Random(4);
      c.canvas.save();
      c.canvas.clipPath(body);
      for (var i = 0; i < 60; i++) {
        final y = rnd.nextDouble() * 0.9;
        final x = (rnd.nextDouble() - 0.5) * 0.2;
        if (math.sin(c.t * 2 + i) > 0.3) {
          c.canvas.drawCircle(l.o(x, y), l.s(0.006), c.fill(_Ctx.lamp));
        }
      }
      c.canvas.restore();
    }
    // A glass tower beside.
    c.canvas.drawRect(
        l.r(0.26, 0, 0.4, 0.3), c.fill(c.shade(const Color(0xFF7D9BB8))));
    _windows(
        c, l, 0.28, 0.02, 0.38, 0.28, 0.035, 0.04, const Color(0xFF5E7A96));
    c.canvas.drawRect(
        l.r(-0.42, 0, -0.28, 0.22), c.fill(c.shade(const Color(0xFFC9B79A))));
    _windows(c, l, -0.4, 0.02, -0.3, 0.2, 0.035, 0.04, const Color(0xFF9A8A70),
        seed: 5);
    // The fountain: jets rising and falling in a row.
    final jet = Paint()
      ..strokeWidth = math.max(1, l.s(0.01))
      ..strokeCap = StrokeCap.round;
    for (var k = -6; k <= 6; k++) {
      final x = k * 0.07;
      final rise = 0.05 + 0.13 * (0.5 + 0.5 * math.sin(c.t * 2.2 + k * 0.6));
      jet.color = (c.night ? const Color(0xFFDDEBFF) : Colors.white)
          .withValues(alpha: c.night ? 0.85 : 0.75);
      c.canvas.drawLine(l.o(x, -0.02), l.o(x, rise), jet);
    }
  }
}

// --- Singapore: Marina Bay Sands ---------------------------------------------

class _Singapore extends _Landmark {
  const _Singapore();

  @override
  double get height => 0.58;
  @override
  double get aspect => 1.5;
  @override
  (double, double) get clear => (0.85, 0.85);
  @override
  _Ground get ground => _Ground.water;
  @override
  _Houses get houses => const _Houses(
      _Roof.low,
      [
        Color(0xFFF2C6B4),
        Color(0xFFB8D8C8),
        Color(0xFFF4E1A7),
        Color(0xFFC9D6EA)
      ],
      Color(0xFFB8552E));
  @override
  Color? treeColor(_Ctx c) => c.shade(const Color(0xFF3F8F5A));

  @override
  void paintFar(_Ctx c, Size size, double horizon) {
    // The tall towers of the business district.
    final w = size.width, h = size.height;
    final col = _farDark(c);
    for (final (x, top, bw) in const [
      (0.06, 0.3, 0.05),
      (0.13, 0.22, 0.045),
      (0.2, 0.36, 0.04),
      (0.86, 0.28, 0.05),
      (0.94, 0.38, 0.045),
    ]) {
      c.canvas.drawRect(
          Rect.fromLTRB(w * x - h * bw, h * top, w * x + h * bw, horizon),
          c.fill(col));
    }
  }

  @override
  void paint(_Ctx c, _L l) {
    final glass = switch (c.time) {
      SceneTime.day => const Color(0xFFA9C2D3),
      SceneTime.sunset => const Color(0xFFB98A9A),
      SceneTime.night => const Color(0xFF3A4A7A),
    };
    final line = c.shade(const Color(0xFF7D93A6));
    var i = 0;
    for (final x in [-0.42, 0.0, 0.42]) {
      c.canvas.drawPath(
          l.poly(
              [(x - 0.12, 0), (x + 0.12, 0), (x + 0.09, 0.8), (x - 0.09, 0.8)]),
          c.fill(glass));
      for (var y = 0.04; y < 0.78; y += 0.04) {
        final inset = 0.12 - 0.03 * y / 0.8;
        c.canvas.drawLine(
            l.o(x - inset, y),
            l.o(x + inset, y),
            _stroke(
                c.night && math.sin(c.t * 0.5 + i++ * 1.3) > 0
                    ? _Ctx.lamp
                    : line,
                math.max(0.5, l.s(0.006))));
      }
    }
    // The SkyPark across the top, sticking out on the right.
    final park = Path();
    final a = l.o(-0.6, 0.8);
    park.moveTo(a.dx, a.dy);
    for (final (x, y) in const [(0.72, 0.8), (0.74, 0.86), (-0.6, 0.86)]) {
      park.lineTo(l.o(x, y).dx, l.o(x, y).dy);
    }
    park.close();
    c.canvas.drawPath(park, c.fill(c.flood(const Color(0xFFE7EBEE))));
    for (var x = -0.55; x < 0.65; x += 0.06) {
      c.canvas.drawCircle(
          l.o(x, 0.88), l.s(0.02), c.fill(c.shade(const Color(0xFF3F8F5A))));
    }
    if (c.night) {
      // The evening light show: beams fanning from the SkyPark.
      for (var k = 0; k < 4; k++) {
        final ang = -math.pi / 2 + 0.7 * math.sin(c.t * 0.6 + k * 1.4);
        final from = l.o(-0.4 + k * 0.3, 0.86);
        final to = from + Offset(math.cos(ang), math.sin(ang)) * l.s(1.4);
        c.canvas.drawLine(
            from,
            to,
            _stroke(
                [const Color(0xFF7FE0FF), const Color(0xFFB07FFF)][k % 2]
                    .withValues(alpha: 0.5),
                math.max(0.8, l.s(0.008))));
      }
    }
  }
}
