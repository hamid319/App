part of 'city_scene.dart';

/// The drawn cities, by `PopularCity.id`.
const _landmarks = <String, _Landmark>{
  'fr_paris': _Paris(),
  'de_berlin': _Berlin(),
  'de_hamburg': _Hamburg(),
  'de_munich': _Munich(),
  'de_cologne': _Cologne(),
  'gb_london': _London(),
  'it_rome': _Rome(),
  'at_vienna': _Vienna(),
  'ch_zurich': _Zurich(),
  'nl_amsterdam': _Amsterdam(),
  'es_barcelona': _Barcelona(),
  'es_madrid': _Madrid(),
  'pt_lisbon': _Lisbon(),
  'it_milan': _Milan(),
  'cz_prague': _Prague(),
  'dk_copenhagen': _Copenhagen(),
  'tr_istanbul': _Istanbul(),
  'gr_athens': _Athens(),
  'us_new_york': _NewYork(),
  'us_san_francisco': _SanFrancisco(),
  'us_los_angeles': _LosAngeles(),
  'jp_tokyo': _Tokyo(),
  'th_bangkok': _Bangkok(),
  'ae_dubai': _Dubai(),
  'sg_singapore': _Singapore(),
};

Paint _stroke(Color c, double width) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round;

/// A slightly darker far colour for things behind the skyline.
Color _farDark(_Ctx c) => Color.lerp(c.sky.far, Colors.black, 0.12)!;

// --- Paris: the Eiffel Tower ------------------------------------------------

class _Paris extends _Landmark {
  const _Paris();

  @override
  double get height => 0.74;
  @override
  double get aspect => 0.42;
  @override
  (double, double) get clear => (0.49, 0.49);
  @override
  _Ground get ground => _Ground.water;
  @override
  _Houses get houses => const _Houses(
      _Roof.mansard, [Color(0xFFE9DCC6), Color(0xFFEFE3CF)], Color(0xFF6F8794));

  @override
  void paintFar(_Ctx c, Size size, double horizon) {
    // A Sacré-Cœur-like dome far on the left.
    final h = size.height;
    final d = Offset(size.width * 0.12, horizon - h * 0.15);
    c.canvas.drawCircle(d, h * 0.045, c.fill(c.sky.far));
    c.canvas.drawRect(
        Rect.fromCenter(
            center: d - Offset(0, h * 0.055),
            width: h * 0.008,
            height: h * 0.03),
        c.fill(c.sky.far));
  }

  Path _body(_L l) {
    final half = Path()
      ..moveTo(l.o(0, 0).dx, l.o(0, 0).dy)
      ..lineTo(l.o(-0.2, 0).dx, l.o(-0.2, 0).dy);
    void quad(double cx, double cy, double x, double y) {
      final a = l.o(cx, cy), b = l.o(x, y);
      half.quadraticBezierTo(a.dx, a.dy, b.dx, b.dy);
    }

    quad(-0.135, 0.13, -0.11, 0.27);
    quad(-0.085, 0.39, -0.062, 0.5);
    quad(-0.034, 0.72, -0.016, 0.9);
    half
      ..lineTo(l.o(0, 0.9).dx, l.o(0, 0.9).dy)
      ..close();
    final mirrored = half.transform((Matrix4.identity()
          ..translateByDouble(l.b.dx, 0, 0, 1)
          ..scaleByDouble(-1, 1, 1, 1)
          ..translateByDouble(-l.b.dx, 0, 0, 1))
        .storage);
    final body = Path.combine(PathOperation.union, half, mirrored);
    final arch = Path()..moveTo(l.o(-0.15, -0.01).dx, l.o(-0.15, -0.01).dy);
    final a1 = l.o(-0.13, 0.16), a2 = l.o(0, 0.175);
    final a3 = l.o(0.13, 0.16), a4 = l.o(0.15, -0.01);
    arch
      ..quadraticBezierTo(a1.dx, a1.dy, a2.dx, a2.dy)
      ..quadraticBezierTo(a3.dx, a3.dy, a4.dx, a4.dy)
      ..close();
    final gap = l.poly(
        const [(-0.06, 0.295), (0.06, 0.295), (0.03, 0.47), (-0.03, 0.47)]);
    return Path.combine(PathOperation.difference, body,
        Path.combine(PathOperation.union, arch, gap));
  }

  @override
  void paint(_Ctx c, _L l) {
    final (tower, lattice) = switch (c.time) {
      SceneTime.day => (const Color(0xFF7A5643), const Color(0xFFA27B63)),
      SceneTime.sunset => (const Color(0xFF3E2638), const Color(0xFF6B3F57)),
      SceneTime.night => (const Color(0xFFE3A43A), const Color(0xFFFFD77A)),
    };
    if (c.night) _beacon(c, l);
    final body = _body(l);
    final bounds = body.getBounds();
    c.canvas.drawPath(
      body,
      c.night
          ? (Paint()
            ..shader = LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [lattice, tower, const Color(0xFFB8741F)],
            ).createShader(bounds))
          : c.fill(tower),
    );
    c.canvas.save();
    c.canvas.clipPath(body);
    final lines = Paint()
      ..color = lattice.withValues(alpha: c.night ? 0.55 : 0.6)
      ..strokeWidth = math.max(0.6, l.th * 0.004);
    final step = l.th * 0.03;
    for (var x = bounds.left - bounds.height; x < bounds.right; x += step) {
      c.canvas.drawLine(Offset(x, bounds.bottom),
          Offset(x + bounds.height * 0.55, bounds.top), lines);
      c.canvas.drawLine(Offset(x + bounds.height * 0.55, bounds.bottom),
          Offset(x, bounds.top), lines);
    }
    c.canvas.restore();
    final deck = c.fill(c.night ? const Color(0xFFFFE19A) : tower);
    void platform(double y, double hw, double hh) => c.canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: l.o(0, y), width: l.s(hw * 2), height: l.s(hh)),
            Radius.circular(l.s(hh) * 0.3),
          ),
          deck,
        );
    platform(0.28, 0.13, 0.03);
    platform(0.495, 0.075, 0.022);
    platform(0.905, 0.026, 0.026);
    c.canvas.drawLine(
        l.o(0, 0.9),
        l.o(0, 1.0),
        _stroke(c.night ? const Color(0xFFFFE19A) : tower,
            math.max(1, l.s(0.012))));
    if (c.night) _sparkle(c, body, bounds, l.th);
  }

  /// The hourly sparkle: white flashes over the tower for a few seconds.
  void _sparkle(_Ctx c, Path body, Rect bounds, double th) {
    final phase = c.t % 10;
    if (phase > 4) return;
    final fade = math.sin(math.pi * phase / 4);
    c.canvas.save();
    c.canvas.clipPath(body);
    final rnd = math.Random(3);
    for (var i = 0; i < 70; i++) {
      final x = bounds.left + rnd.nextDouble() * bounds.width;
      final y = bounds.top + rnd.nextDouble() * bounds.height;
      final blink = math.sin(c.t * 22 + i * 1.7);
      if (blink < 0.55) continue;
      c.canvas.drawCircle(Offset(x, y), th * 0.009,
          c.fill(Colors.white.withValues(alpha: fade * blink)));
    }
    c.canvas.restore();
  }

  void _beacon(_Ctx c, _L l) {
    final top = l.o(0, 0.95);
    final reach = l.s(1.6) * math.cos(c.t * 0.9);
    final spread = l.s(0.05);
    final end = top + Offset(reach, -spread * 0.2);
    c.canvas.drawPath(
      Path()
        ..moveTo(top.dx, top.dy)
        ..lineTo(end.dx, end.dy - spread)
        ..lineTo(end.dx, end.dy + spread)
        ..close(),
      Paint()
        ..shader = LinearGradient(colors: [
          const Color(0xFFFFF1C4).withValues(alpha: 0.5),
          const Color(0xFFFFF1C4).withValues(alpha: 0),
        ]).createShader(Rect.fromPoints(top, end + Offset(0, spread))),
    );
    c.canvas.drawCircle(top, l.s(0.02), c.fill(const Color(0xFFFFF6D8)));
  }
}

// --- Berlin: the Brandenburg Gate, the TV tower behind ----------------------

class _Berlin extends _Landmark {
  const _Berlin();

  @override
  double get height => 0.42;
  @override
  double get aspect => 1.6;
  @override
  (double, double) get clear => (0.88, 0.88);
  @override
  _Ground get ground => _Ground.square;
  @override
  _Houses get houses => const _Houses(
      _Roof.flat,
      [Color(0xFFE8E0D2), Color(0xFFD9CFC0), Color(0xFFE2D6C2)],
      Color(0xFF8A8F94));
  @override
  _Vehicle? get vehicle => const _Vehicle(_VehicleKind.bus, Color(0xFFF2C400));

  @override
  void paintFar(_Ctx c, Size size, double horizon) {
    final h = size.height;
    final x = size.width * 0.88;
    final col = _farDark(c);
    c.canvas.drawLine(Offset(x, horizon), Offset(x, h * 0.12),
        _stroke(col, math.max(2, h * 0.022)));
    final ball = Offset(x, h * 0.3);
    c.canvas.drawCircle(ball, h * 0.05, c.fill(col));
    c.canvas.drawRect(
        Rect.fromCenter(center: ball, width: h * 0.1, height: h * 0.012),
        c.fill(c.night ? _Ctx.lamp.withValues(alpha: 0.8) : c.sky.far));
    c.canvas.drawLine(Offset(x, h * 0.12), Offset(x, h * 0.04),
        _stroke(col, math.max(1, h * 0.008)));
    if (!c.day && math.sin(c.t * 3) > 0) {
      c.canvas.drawCircle(
          Offset(x, h * 0.04), h * 0.01, c.fill(const Color(0xFFFF4D4D)));
    }
  }

  @override
  void paint(_Ctx c, _L l) {
    final sand = c.flood(const Color(0xFFE4D1A8));
    final shadow = c.flood(const Color(0xFFC4AA7C));
    c.canvas.drawRect(l.r(-0.76, 0, 0.76, 0.04), c.fill(shadow));
    for (var k = 0; k < 6; k++) {
      final x = -0.62 + k * 0.248;
      c.canvas.drawRect(l.r(x - 0.045, 0.04, x + 0.045, 0.6), c.fill(sand));
      c.canvas.drawRect(l.r(x - 0.008, 0.06, x + 0.008, 0.57),
          c.fill(shadow.withValues(alpha: 0.7)));
      c.canvas.drawRect(l.r(x - 0.06, 0.58, x + 0.06, 0.62), c.fill(shadow));
    }
    // The outer wings.
    for (final x in [-0.72, 0.72]) {
      c.canvas.drawRect(l.r(x - 0.04, 0.04, x + 0.04, 0.6), c.fill(sand));
    }
    c.canvas.drawRect(l.r(-0.76, 0.62, 0.76, 0.73), c.fill(sand));
    c.canvas.drawRect(l.r(-0.76, 0.66, 0.76, 0.675), c.fill(shadow));
    c.canvas.drawRect(l.r(-0.79, 0.73, 0.79, 0.76), c.fill(shadow));
    c.canvas.drawRect(l.r(-0.5, 0.76, 0.5, 0.86), c.fill(sand));
    c.canvas.drawRect(l.r(-0.32, 0.86, 0.32, 0.9), c.fill(sand));

    // The quadriga in green copper.
    final copper = c.fill(c.flood(const Color(0xFF4E8C74)));
    c.canvas.drawRect(l.r(-0.07, 0.9, 0.07, 0.98), copper);
    for (final x in [-0.2, -0.08, 0.08, 0.2]) {
      final dir = x < 0 ? -1.0 : 1.0;
      c.canvas.drawOval(
          Rect.fromCenter(
              center: l.o(x, 0.95), width: l.s(0.1), height: l.s(0.065)),
          copper);
      c.canvas.drawPath(
          l.poly([
            (x + dir * 0.02, 0.96),
            (x + dir * 0.05, 1.05),
            (x + dir * 0.075, 1.04),
            (x + dir * 0.045, 0.94),
          ]),
          copper);
      c.canvas.drawLine(l.o(x + dir * 0.03, 0.93), l.o(x + dir * 0.06, 0.97),
          _stroke(copper.color, math.max(1, l.s(0.014))));
    }
    c.canvas.drawPath(
        l.poly(const [
          (-0.022, 0.98),
          (0.022, 0.98),
          (0.012, 1.12),
          (-0.012, 1.12)
        ]),
        copper);
    c.canvas.drawCircle(l.o(0, 1.14), l.s(0.02), copper);
    c.canvas.drawLine(l.o(0.025, 1.0), l.o(0.05, 1.3),
        _stroke(copper.color, math.max(1, l.s(0.01))));
    c.canvas.drawCircle(l.o(0.05, 1.3), l.s(0.032),
        _stroke(copper.color, math.max(1, l.s(0.012))));
  }
}

// --- Hamburg: the Elbphilharmonie, harbour cranes behind --------------------

class _Hamburg extends _Landmark {
  const _Hamburg();

  @override
  double get height => 0.5;
  @override
  double get aspect => 1.6;
  @override
  (double, double) get clear => (0.86, 0.86);
  @override
  double get wideX => 0.56;
  @override
  _Ground get ground => _Ground.water;
  @override
  _Houses get houses => const _Houses(
      _Roof.gable,
      [
        Color(0xFF9C4A35),
        Color(0xFFB45D41),
        Color(0xFF8A3F2E),
        Color(0xFFA85440)
      ],
      Color(0xFF3D3A3C));

  @override
  void paintFar(_Ctx c, Size size, double horizon) {
    final w = size.width, h = size.height;
    final col = _farDark(c);
    final p = _stroke(col, math.max(1.5, h * 0.012));
    for (final (x, top, boom) in [(0.9, 0.3, -0.14), (0.97, 0.36, -0.1)]) {
      final base = Offset(w * x, horizon);
      final head = Offset(w * x, h * top);
      c.canvas.drawLine(base, head, p);
      c.canvas.drawLine(head, head + Offset(h * boom * 1.6, 0), p);
      c.canvas.drawLine(head + Offset(h * boom * 1.4, 0),
          head + Offset(h * boom * 1.4, h * 0.12), _stroke(col, 1));
    }
  }

  Path _glass(_L l) {
    final p = Path();
    final s = l.o(-0.78, 0.43);
    p.moveTo(s.dx, s.dy);
    void line(double x, double y) {
      final q = l.o(x, y);
      p.lineTo(q.dx, q.dy);
    }

    void quad(double cx, double cy, double x, double y) {
      final a = l.o(cx, cy), b = l.o(x, y);
      p.quadraticBezierTo(a.dx, a.dy, b.dx, b.dy);
    }

    line(-0.78, 0.76);
    quad(-0.56, 1.06, -0.3, 0.86);
    quad(-0.04, 1.1, 0.25, 0.87);
    quad(0.5, 1.02, 0.78, 0.8);
    line(0.78, 0.43);
    return p..close();
  }

  @override
  void paint(_Ctx c, _L l) {
    // The brick warehouse.
    c.canvas.drawRect(
        l.r(-0.78, 0, 0.78, 0.43), c.fill(c.flood(const Color(0xFF8E4A34))));
    var i = 0;
    for (var y = 0.05; y < 0.38; y += 0.065) {
      for (var x = -0.73; x < 0.72; x += 0.07) {
        c.canvas.drawRect(l.r(x, y, x + 0.03, y + 0.035),
            c.fill(c.window(i++, const Color(0xFF5B2F22))));
      }
    }
    // The glass wave on top.
    final glass = _glass(l);
    final bounds = glass.getBounds();
    final colors = switch (c.time) {
      SceneTime.day => [const Color(0xFFCFE3EE), const Color(0xFF8DB7CF)],
      SceneTime.sunset => [const Color(0xFFF7B892), const Color(0xFF9A7298)],
      SceneTime.night => [const Color(0xFF6F86C9), const Color(0xFF2C3A70)],
    };
    c.canvas.drawPath(
        glass,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ).createShader(bounds));
    c.canvas.save();
    c.canvas.clipPath(glass);
    var k = 0;
    for (var y = 0.47; y < 1.0; y += 0.055) {
      for (var x = -0.76; x < 0.78; x += 0.06) {
        k++;
        final lit = c.night && math.sin(c.t * 0.4 + k * 1.9) > 0.1;
        c.canvas.drawOval(
          Rect.fromCenter(
              center: l.o(x + (y * 10 % 2 < 1 ? 0 : 0.03), y),
              width: l.s(0.035),
              height: l.s(0.022)),
          c.fill(lit
              ? _Ctx.lamp.withValues(alpha: 0.9)
              : Colors.white.withValues(alpha: c.night ? 0.12 : 0.45)),
        );
      }
    }
    c.canvas.restore();
    // The white roof edge and the dark joint.
    final top = Path();
    final s = l.o(-0.78, 0.76);
    top.moveTo(s.dx, s.dy);
    for (final (cx, cy, x, y) in const [
      (-0.56, 1.06, -0.3, 0.86),
      (-0.04, 1.1, 0.25, 0.87),
      (0.5, 1.02, 0.78, 0.8),
    ]) {
      final a = l.o(cx, cy), b = l.o(x, y);
      top.quadraticBezierTo(a.dx, a.dy, b.dx, b.dy);
    }
    c.canvas.drawPath(top,
        _stroke(c.flood(const Color(0xFFF4F6F7)), math.max(1.5, l.s(0.03))));
    c.canvas.drawRect(
        l.r(-0.78, 0.42, 0.78, 0.45), c.fill(c.shade(const Color(0xFF3D3A3C))));
  }
}

// --- Munich: the Frauenkirche, the Alps behind -------------------------------

class _Munich extends _Landmark {
  const _Munich();

  @override
  double get height => 0.72;
  @override
  double get aspect => 0.9;
  @override
  (double, double) get clear => (0.5, 0.5);
  @override
  _Ground get ground => _Ground.square;
  @override
  _Houses get houses => const _Houses(
      _Roof.gable,
      [
        Color(0xFFF3EBDD),
        Color(0xFFEEDFC4),
        Color(0xFFF6E6CF),
        Color(0xFFE9D3B5)
      ],
      Color(0xFFA8492F));
  @override
  _Vehicle? get vehicle => const _Vehicle(_VehicleKind.tram, Color(0xFF2B6CB0));

  @override
  void paintFar(_Ctx c, Size size, double horizon) =>
      _mountains(c, size, horizon);

  @override
  void paint(_Ctx c, _L l) {
    final brick = c.flood(const Color(0xFFB4603F));
    final brickDark = c.flood(const Color(0xFF8F4630));
    c.canvas.drawRect(l.r(-0.42, 0, 0.42, 0.36), c.fill(brick));
    c.canvas.drawPath(
        l.poly(const [(-0.44, 0.36), (-0.3, 0.6), (0.3, 0.6), (0.44, 0.36)]),
        c.fill(c.flood(const Color(0xFF8A3B27))));
    for (final x in [-0.2, 0.2]) {
      c.canvas.drawRect(l.r(x - 0.11, 0, x + 0.11, 0.78), c.fill(brick));
      c.canvas.drawRect(l.r(x + 0.06, 0, x + 0.11, 0.78), c.fill(brickDark));
      for (final dx in [-0.04, 0.01]) {
        c.canvas.drawRRect(
          RRect.fromRectAndCorners(l.r(x + dx, 0.5, x + dx + 0.03, 0.64),
              topLeft: Radius.circular(l.s(0.015)),
              topRight: Radius.circular(l.s(0.015))),
          c.fill(c.night ? _Ctx.lamp.withValues(alpha: 0.8) : brickDark),
        );
      }
      c.canvas.drawCircle(
          l.o(x, 0.705), l.s(0.035), c.fill(c.flood(const Color(0xFFE8D8A8))));
      // The "Welsche Hauben": rounded green copper caps.
      final a = l.o(x - 0.11, 0.78), b = l.o(x + 0.11, 0.78);
      final top = l.o(x, 0.98);
      final cap = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(l.o(x - 0.15, 0.87).dx, l.o(x - 0.15, 0.87).dy,
            l.o(x - 0.07, 0.96).dx, l.o(x - 0.07, 0.96).dy, top.dx, top.dy)
        ..cubicTo(l.o(x + 0.07, 0.96).dx, l.o(x + 0.07, 0.96).dy,
            l.o(x + 0.15, 0.87).dx, l.o(x + 0.15, 0.87).dy, b.dx, b.dy)
        ..close();
      c.canvas.drawPath(cap, c.fill(c.flood(const Color(0xFF5E9C82))));
      c.canvas.drawRect(l.r(x - 0.012, 0.97, x + 0.012, 1.03),
          c.fill(c.flood(const Color(0xFF5E9C82))));
      c.canvas.drawCircle(
          l.o(x, 1.04), l.s(0.012), c.fill(const Color(0xFFE0B64A)));
    }
    c.canvas.drawRRect(
        RRect.fromRectAndCorners(l.r(-0.05, 0, 0.05, 0.16),
            topLeft: Radius.circular(l.s(0.05)),
            topRight: Radius.circular(l.s(0.05))),
        c.fill(c.shade(const Color(0xFF5A2A1C))));
  }
}

// --- Cologne: the cathedral by the Rhine ------------------------------------

class _Cologne extends _Landmark {
  const _Cologne();

  @override
  double get height => 0.76;
  @override
  double get aspect => 0.7;
  @override
  (double, double) get clear => (0.42, 0.42);
  @override
  _Ground get ground => _Ground.water;
  @override
  _Houses get houses => const _Houses(
      _Roof.gable,
      [
        Color(0xFFE9C9A0),
        Color(0xFFD98F6F),
        Color(0xFFEED9A8),
        Color(0xFFBCCFD8),
        Color(0xFFE3B7A0),
      ],
      Color(0xFF4E5B66));

  void _gothicWindow(
      _Ctx c, _L l, double x, double y0, double y1, double w, Color color) {
    c.canvas.drawPath(
        l.poly([
          (x - w / 2, y0),
          (x + w / 2, y0),
          (x + w / 2, y1 - w * 0.6),
          (x, y1),
          (x - w / 2, y1 - w * 0.6),
        ]),
        c.fill(color));
  }

  @override
  void paint(_Ctx c, _L l) {
    final stone = c.flood(const Color(0xFF7A746A));
    final dark = c.flood(const Color(0xFF59544C));
    final glass = c.night
        ? _Ctx.lamp.withValues(alpha: 0.75)
        : c.shade(const Color(0xFF3E3A35));
    // Middle facade and its gable.
    c.canvas.drawRect(l.r(-0.08, 0, 0.08, 0.46), c.fill(stone));
    c.canvas.drawPath(
        l.poly(const [(-0.08, 0.46), (0, 0.56), (0.08, 0.46)]), c.fill(stone));
    _gothicWindow(c, l, 0, 0.2, 0.42, 0.09, glass);
    _gothicWindow(c, l, 0, 0, 0.15, 0.07, c.shade(const Color(0xFF2E2A26)));
    for (final x in [-0.2, 0.2]) {
      c.canvas.drawRect(l.r(x - 0.13, 0, x + 0.13, 0.6), c.fill(stone));
      for (final bx in [x - 0.13, x - 0.015, x + 0.1]) {
        c.canvas.drawRect(l.r(bx, 0, bx + 0.03, 0.6), c.fill(dark));
      }
      _gothicWindow(c, l, x - 0.055, 0.1, 0.3, 0.05, glass);
      _gothicWindow(c, l, x + 0.055, 0.1, 0.3, 0.05, glass);
      _gothicWindow(c, l, x, 0.36, 0.56, 0.07, glass);
      // Pinnacles on the corners.
      for (final px in [x - 0.115, x + 0.115]) {
        c.canvas.drawPath(
            l.poly([(px - 0.018, 0.6), (px, 0.69), (px + 0.018, 0.6)]),
            c.fill(stone));
      }
      // The spire with crockets along its edges and bands across.
      c.canvas.drawPath(
          l.poly([(x - 0.1, 0.6), (x, 1.0), (x + 0.1, 0.6)]), c.fill(stone));
      for (var k = 1; k < 7; k++) {
        final f = k / 7;
        final y = 0.6 + 0.4 * f;
        final half = 0.1 * (1 - f);
        c.canvas.drawLine(l.o(x - half, y), l.o(x + half, y),
            _stroke(dark, math.max(0.8, l.s(0.006))));
        for (final dir in [-1.0, 1.0]) {
          c.canvas.drawCircle(
              l.o(x + dir * (half + 0.008), y), l.s(0.009), c.fill(stone));
        }
      }
      c.canvas.drawCircle(l.o(x, 1.01), l.s(0.016), c.fill(stone));
    }
  }
}

// --- London: Big Ben and Parliament, the London Eye behind ------------------

class _London extends _Landmark {
  const _London();

  @override
  double get height => 0.72;
  @override
  double get aspect => 0.5;
  @override
  (double, double) get clear => (0.16, 1.0);
  @override
  double get wideX => 0.38;
  @override
  _Ground get ground => _Ground.water;
  @override
  _Houses get houses => const _Houses(
      _Roof.flat,
      [
        Color(0xFFA75B43),
        Color(0xFFB9805F),
        Color(0xFFC9B79A),
        Color(0xFF9C6A50)
      ],
      Color(0xFF4A4040));

  @override
  void paintFar(_Ctx c, Size size, double horizon) {
    final w = size.width, h = size.height;
    final centre = Offset(w * 0.12, horizon - h * 0.3);
    final r = h * 0.24;
    final rim = c.night
        ? Color.lerp(const Color(0xFF7FB6FF), const Color(0xFFFF7FC8),
            0.5 + 0.5 * math.sin(c.t * 0.5))!
        : Color.lerp(c.sky.far, Colors.white, 0.35)!;
    final thin = _stroke(rim.withValues(alpha: 0.8), math.max(0.6, h * 0.004));
    final turn = c.t * 0.05;
    for (var k = 0; k < 16; k++) {
      final a = turn + k * math.pi / 8;
      final p = centre + Offset(math.cos(a), math.sin(a)) * r;
      c.canvas.drawLine(centre, p, thin);
      c.canvas.drawCircle(p, h * 0.01, c.fill(rim));
    }
    c.canvas.drawCircle(centre, r, _stroke(rim, math.max(1, h * 0.008)));
    final leg = _stroke(_farDark(c), math.max(1.2, h * 0.01));
    c.canvas.drawLine(centre, Offset(centre.dx - r * 0.5, horizon), leg);
    c.canvas.drawLine(centre, Offset(centre.dx + r * 0.2, horizon), leg);
  }

  @override
  void paint(_Ctx c, _L l) {
    final stone = c.flood(const Color(0xFFD8BC8C));
    final dark = c.flood(const Color(0xFFB89A6A));
    final slate = c.shade(const Color(0xFF3F4A55));
    const gold = Color(0xFFD9A93E);
    // The Palace of Westminster to the right.
    c.canvas.drawRect(l.r(0.07, 0, 0.98, 0.26), c.fill(stone));
    c.canvas.drawRect(l.r(0.07, 0.26, 0.98, 0.29), c.fill(dark));
    var i = 0;
    for (var x = 0.12; x < 0.95; x += 0.045) {
      for (final y in [0.05, 0.15]) {
        c.canvas.drawRect(l.r(x, y, x + 0.018, y + 0.07),
            c.fill(c.window(i++, const Color(0xFF8A7552))));
      }
    }
    for (var x = 0.14; x < 0.97; x += 0.13) {
      c.canvas.drawRect(l.r(x - 0.015, 0.26, x + 0.015, 0.34), c.fill(stone));
      c.canvas.drawPath(
          l.poly([(x - 0.017, 0.34), (x, 0.39), (x + 0.017, 0.34)]),
          c.fill(slate));
    }
    // The Elizabeth Tower.
    c.canvas.drawRect(l.r(-0.075, 0, 0.075, 0.6), c.fill(stone));
    for (final x in [-0.045, -0.015, 0.015, 0.045]) {
      c.canvas.drawRect(l.r(x - 0.004, 0.04, x + 0.004, 0.58), c.fill(dark));
    }
    c.canvas.drawRect(l.r(-0.095, 0.6, 0.095, 0.765), c.fill(stone));
    final face = l.o(0, 0.682);
    final fr = l.s(0.064);
    c.canvas.drawCircle(face, fr,
        c.fill(c.night ? const Color(0xFFFFF2C2) : const Color(0xFFF6EFD9)));
    c.canvas.drawCircle(face, fr, _stroke(gold, math.max(1, l.s(0.012))));
    final hands = _stroke(const Color(0xFF1E2228), math.max(1, l.s(0.009)));
    final minute = c.t * 0.25;
    c.canvas.drawLine(face,
        face + Offset(math.sin(minute), -math.cos(minute)) * fr * 0.82, hands);
    c.canvas.drawLine(
        face,
        face + Offset(math.sin(minute / 12), -math.cos(minute / 12)) * fr * 0.5,
        hands);
    c.canvas.drawRect(l.r(-0.08, 0.765, 0.08, 0.82), c.fill(stone));
    for (final x in [-0.045, 0, 0.045]) {
      c.canvas.drawRRect(
        RRect.fromRectAndCorners(l.r(x - 0.014, 0.775, x + 0.014, 0.81),
            topLeft: Radius.circular(l.s(0.014)),
            topRight: Radius.circular(l.s(0.014))),
        c.fill(c.night ? _Ctx.lamp : dark),
      );
    }
    c.canvas.drawPath(l.poly(const [(-0.085, 0.82), (0, 0.98), (0.085, 0.82)]),
        c.fill(slate));
    for (final x in [-0.085, 0.085]) {
      c.canvas.drawPath(
          l.poly([(x - 0.012, 0.82), (x, 0.875), (x + 0.012, 0.82)]),
          c.fill(gold));
    }
    c.canvas.drawLine(
        l.o(0, 0.97), l.o(0, 1.02), _stroke(gold, math.max(1, l.s(0.01))));
  }
}

// --- Rome: the Colosseum between umbrella pines -----------------------------

class _Rome extends _Landmark {
  const _Rome();

  @override
  double get height => 0.42;
  @override
  double get aspect => 2.0;
  @override
  (double, double) get clear => (1.08, 1.1);
  @override
  double get wideX => 0.56;
  @override
  _Ground get ground => _Ground.square;
  @override
  _Houses get houses => const _Houses(
      _Roof.low,
      [
        Color(0xFFE8B67D),
        Color(0xFFD9925C),
        Color(0xFFF0CF9C),
        Color(0xFFE7A36B)
      ],
      Color(0xFFB8552E));
  @override
  _Vehicle? get vehicle =>
      const _Vehicle(_VehicleKind.scooter, Color(0xFF7FCDB8));

  @override
  void paintFar(_Ctx c, Size size, double horizon) {
    // St Peter's dome far on the left.
    final h = size.height;
    final x = size.width * 0.1;
    final col = _farDark(c);
    c.canvas.drawRect(
        Rect.fromLTRB(x - h * 0.06, horizon - h * 0.2, x + h * 0.06, horizon),
        c.fill(col));
    c.canvas.drawArc(
        Rect.fromCenter(
            center: Offset(x, horizon - h * 0.2),
            width: h * 0.13,
            height: h * 0.16),
        math.pi,
        math.pi,
        true,
        c.fill(col));
    c.canvas.drawRect(
        Rect.fromCenter(
            center: Offset(x, horizon - h * 0.3),
            width: h * 0.014,
            height: h * 0.04),
        c.fill(col));
  }

  @override
  void paint(_Ctx c, _L l) {
    final stone = c.flood(const Color(0xFFE2C496));
    final band = c.flood(const Color(0xFFC2A06E));
    final outline = l.poly(const [
      (-0.95, 0),
      (-0.95, 0.94),
      (-0.6, 0.99),
      (-0.2, 1.0),
      (0.2, 1.0),
      (0.3, 0.96),
      (0.36, 0.87),
      (0.44, 0.85),
      (0.5, 0.77),
      (0.95, 0.72),
      (0.95, 0),
    ]);
    c.canvas.drawPath(outline, c.fill(stone));
    c.canvas.save();
    c.canvas.clipPath(outline);
    final arch = c.night
        ? _Ctx.lamp.withValues(alpha: 0.85)
        : c.shade(const Color(0xFF8A6844));
    for (final (y0, y1) in const [(0.03, 0.22), (0.3, 0.48), (0.55, 0.73)]) {
      for (var x = -0.9; x < 0.92; x += 0.105) {
        c.canvas.drawRRect(
          RRect.fromRectAndCorners(l.r(x, y0, x + 0.062, y1),
              topLeft: Radius.circular(l.s(0.031)),
              topRight: Radius.circular(l.s(0.031))),
          c.fill(arch),
        );
      }
    }
    for (var x = -0.88; x < 0.92; x += 0.21) {
      c.canvas.drawRect(l.r(x, 0.84, x + 0.04, 0.9), c.fill(arch));
    }
    for (final y in [0.25, 0.51, 0.76]) {
      c.canvas.drawRect(l.r(-1, y, 1, y + 0.03), c.fill(band));
    }
    // Rounder at the ends.
    final bounds = outline.getBounds();
    c.canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(colors: [
          Colors.black.withValues(alpha: 0.18),
          Colors.transparent,
          Colors.transparent,
          Colors.black.withValues(alpha: 0.22),
        ], stops: const [
          0,
          0.25,
          0.7,
          1
        ]).createShader(bounds),
    );
    c.canvas.restore();

    // Umbrella pines on both sides.
    for (final (x, s) in const [(-1.02, 1.0), (1.03, 0.85)]) {
      final trunk = _stroke(c.shade(const Color(0xFF6B4A33)), l.s(0.035));
      c.canvas.drawLine(l.o(x, 0), l.o(x + 0.04 * s, 0.75 * s), trunk);
      final crown = c.fill(c.shade(const Color(0xFF3F6B45)));
      c.canvas.drawOval(
          Rect.fromCenter(
              center: l.o(x + 0.04 * s, 0.8 * s),
              width: l.s(0.5 * s),
              height: l.s(0.16 * s)),
          crown);
      c.canvas.drawOval(
          Rect.fromCenter(
              center: l.o(x - 0.06 * s, 0.86 * s),
              width: l.s(0.3 * s),
              height: l.s(0.12 * s)),
          crown);
    }
  }
}
