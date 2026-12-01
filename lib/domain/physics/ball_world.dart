import 'dart:math' as math;
import 'dart:typed_data';

/// The balls of the play area and their physics (plan.md, HU-02). Pure Dart,
/// no allocation per frame: every ball lives in fixed arrays of [capacity].
///
/// - Fixed step of [timeStep] with an accumulator; at most
///   [maxStepsPerFrame] per frame (a late frame drops the rest, no spiral).
/// - Semi-implicit Euler prediction (explicit velocity, for impulses and
///   throws), gravity as a unit vector times 2.2 × height px/s².
/// - Contacts are solved on positions (ball-ball through a uniform grid,
///   then the walls, which keep every ball inside the area); velocities are
///   then taken from what really moved, plus a restitution pass. This keeps
///   piles of 250 balls still and without overlaps.
/// - Noise: balls resting on the wall gravity points to, or on another
///   ball, are thrown back at level/100 × sensitivity × [jumpSpeed] ×
///   random[0.7, 1].
/// - Hands (HU-07): a [pin]ned ball is moved only by [dragTo] and pushes
///   the others with infinite mass, until [release] throws it.
class BallWorld {
  new({required this._random});

  static const int capacity = 250;
  static const double timeStep = 1 / 120;
  static const int maxStepsPerFrame = 4;

  /// [variant] is drawn from 0 to this: lcm(1..10), also a multiple of 36,
  /// so `variant % n` is even for every theme's variant count.
  static const int variantSpan = 2520;

  static const double _gravityPerHeight = 2.2;
  static const double _jumpShare = 0.85;
  static const double _reducedJumpShare = 0.30;
  static const double _ballRestitution = 0.45;
  static const double _wallRestitution = 0.35;
  static const double _reducedRestitution = 0.2;
  static const double _floorFriction = 0.985;
  static const double _positionCorrection = 0.8;
  static const int _iterations = 4;

  /// Each ball is the mean radius × [0.7, [maxScale]].
  static const double maxScale = 1.3;
  static const double _minScale = 0.7;
  static const double _scaleRange = maxScale - _minScale;

  /// [flags] bit: held by a pointer (HU-07). It does not move by itself,
  /// keeps the velocity it is given and pushes the others (infinite mass).
  static const int pinnedFlag = 1;

  /// [flags] bit: being popped (HU-09); for the painter, no physics.
  static const int poppingFlag = 2;
  static const double _minKick = 0.7;

  /// Contacts slower than this do not bounce (balls lie still instead of
  /// trembling on the floor or on each other).
  static const double _restingContactSpeed = 30;

  /// Balls this close count as touching for bounces.
  static const double _contactSlop = 0.5;

  /// "On the floor": closer than this to the wall gravity points to…
  static const double _groundGap = 1.5;

  /// …and not moving into it faster than this.
  static const double _groundSpeed = 30;

  /// No noise impulse at or below this level.
  static const double minLevel = 5;

  /// The world rests when no ball moves faster than this on average…
  static const double _restSpeed = 4;

  /// …over this long: no ball ends up further than [_restSpeed] ×
  /// [_restDuration] (2 px) from where it was. Measured as a distance, not
  /// per step: a jammed pile can shake a ball a fraction of a pixel back
  /// and forth for ever, which nobody sees.
  static const double _restDuration = 0.5;

  final math.Random _random;

  final Float64List x = Float64List(capacity);
  final Float64List y = Float64List(capacity);
  final Float64List vx = Float64List(capacity);
  final Float64List vy = Float64List(capacity);
  final Float64List radius = Float64List(capacity);

  /// Rotation in radians, clockwise, from rolling along the floor.
  final Float64List angle = Float64List(capacity);

  /// Which look of the theme (`variant % variantCount`).
  final Uint16List variant = Uint16List(capacity);

  /// [pinnedFlag], [poppingFlag]; 0 for a new ball.
  final Uint8List flags = Uint8List(capacity);

  final Float64List _scale = Float64List(capacity);
  final Float64List _inverseMass = Float64List(capacity);
  final Float64List _lastX = Float64List(capacity);
  final Float64List _lastY = Float64List(capacity);
  final Float64List _lastVx = Float64List(capacity);
  final Float64List _lastVy = Float64List(capacity);
  final Int32List _next = Int32List(capacity);

  /// Where every ball was when the current rest count started.
  final Float64List _restX = Float64List(capacity);
  final Float64List _restY = Float64List(capacity);
  bool _restAnchored = false;

  /// 1 when the ball rests on the floor or, through a chain of resting
  /// balls, on it: as of the last step, and being found in this one.
  Uint8List _supported = Uint8List(capacity);
  Uint8List _supportedNext = Uint8List(capacity);
  Int32List _cells = Int32List(0);
  int _columns = 1;
  int _rows = 1;
  double _cellSize = 1;

  // Tear-offs kept once: no closure allocated per step.
  late final void Function(int, int) _separatePair = _separate;
  late final void Function(int, int) _bouncePair = _bounceBalls;

  int _count = 0;
  double _width = 0;
  double _height = 0;
  double _meanRadius = 0;
  double _gx = 0;
  double _gy = 1;
  double _accumulator = 0;
  double _restTime = 0;

  /// Lower jumps and softer bounces.
  bool reducedMotion = false;

  int get count => _count;

  /// Unit vector gravity pulls along (theme, tilt).
  double get gravityX => _gx;
  double get gravityY => _gy;
  double get width => _width;
  double get height => _height;

  /// Radius of a ball of average size.
  double get meanRadius => _meanRadius;

  /// Largest radius a ball can have at the current mean radius.
  double get maxRadius => _meanRadius * (_minScale + _scaleRange);

  /// Launch speed of a full jump: 85 % of the height (30 % with reduced
  /// motion).
  double get jumpSpeed => math.sqrt(2 * _gravity * _jumpHeightShare * _height);

  /// Nothing has moved for half a second: no need to draw frames.
  bool get isResting => _restTime >= _restDuration;

  double get _gravity => _gravityPerHeight * _height;
  double get _jumpHeightShare => reducedMotion ? _reducedJumpShare : _jumpShare;

  /// Sets the play area and how many balls it holds. Balls that stay keep
  /// their place (moved back inside if needed); new ones appear at random
  /// places; extra ones are removed from the end.
  void resize(
    double width,
    double height, {
    required int count,
    required double meanRadius,
  }) {
    RangeError.checkValueInInterval(count, 0, capacity, 'count');
    _width = width;
    _height = height;
    _meanRadius = meanRadius;
    for (var i = 0; i < count; i++) {
      if (i >= _count) _spawn(i);
      final r = meanRadius * _scale[i];
      radius[i] = r;
      _inverseMass[i] = 1 / (r * r);
      x[i] = _clamp(x[i], r, width - r);
      y[i] = _clamp(y[i], r, height - r);
    }
    _count = count;
    _cellSize = math.max(1, 2 * maxRadius);
    _columns = math.max(1, (width / _cellSize).ceil());
    _rows = math.max(1, (height / _cellSize).ceil());
    if (_cells.length != _columns * _rows) {
      _cells = Int32List(_columns * _rows);
    }
    _restartRest();
  }

  /// Direction gravity pulls to; any length (it is normalised).
  void setGravityDirection(double dx, double dy) {
    final length = math.sqrt(dx * dx + dy * dy);
    if (length == 0) return;
    _gx = dx / length;
    _gy = dy / length;
    _restartRest();
  }

  /// Adds the same velocity (px/s) to every ball.
  void impulseAll(double vx, double vy) {
    for (var i = 0; i < _count; i++) {
      this.vx[i] += vx;
      this.vy[i] += vy;
    }
    _restartRest();
  }

  /// The free ball under ([px], [py]), or -1. With [minRadius], small balls
  /// are hit as if they were that big (finger-sized targets); of several,
  /// the nearest centre wins.
  int hitTest(double px, double py, {double minRadius = 0}) {
    var best = -1;
    var bestDistance = double.infinity;
    for (var i = 0; i < _count; i++) {
      if (_isPinned(i)) continue;
      final dx = px - x[i];
      final dy = py - y[i];
      final distance = dx * dx + dy * dy;
      final reach = math.max(radius[i], minRadius);
      if (distance <= reach * reach && distance < bestDistance) {
        best = i;
        bestDistance = distance;
      }
    }
    return best;
  }

  /// Ball [i] is held where it is ([pinnedFlag]), still.
  void pin(int i) {
    flags[i] |= pinnedFlag;
    vx[i] = 0;
    vy[i] = 0;
    _restTime = 0;
  }

  /// Moves held ball [i] to ([px], [py]), kept inside the area.
  void dragTo(int i, double px, double py) {
    final r = radius[i];
    x[i] = _clamp(px, r, _width - r);
    y[i] = _clamp(py, r, _height - r);
    _restTime = 0;
  }

  /// Lets ball [i] go with velocity ([vx], [vy]) px/s.
  void release(int i, double vx, double vy) {
    flags[i] &= ~pinnedFlag;
    this.vx[i] = vx;
    this.vy[i] = vy;
    _restTime = 0;
  }

  /// Free balls resting on the floor jump at [speed] × random[0.7, 1].
  void kickGrounded(double speed) {
    for (var i = 0; i < _count; i++) {
      if (!_isPinned(i) && _isSupported(i)) _kick(i, speed);
    }
    _restTime = 0;
  }

  /// Simulates [dt] seconds with the noise [level] (0–100) and
  /// [sensitivity] (1 = 100 %).
  void advance(double dt, {double level = 0, double sensitivity = 1}) {
    if (_count == 0) return;
    final kick = level > minLevel ? level / 100 * sensitivity * jumpSpeed : 0.0;
    _accumulator += dt;
    var steps = 0;
    // The tolerance absorbs rounding in dt sums like 1/60 = 2 × 1/120.
    while (_accumulator >= timeStep - 1e-9) {
      if (steps == maxStepsPerFrame) {
        _accumulator = 0;
        break;
      }
      _step(kick);
      _accumulator -= timeStep;
      steps++;
    }
  }

  void _spawn(int i) {
    _scale[i] = _minScale + _scaleRange * _random.nextDouble();
    variant[i] = _random.nextInt(variantSpan);
    final r = _meanRadius * _scale[i];
    x[i] = r + _random.nextDouble() * math.max(0, _width - 2 * r);
    y[i] = r + _random.nextDouble() * math.max(0, _height - 2 * r);
    vx[i] = 0;
    vy[i] = 0;
    angle[i] = 0;
    _supported[i] = 0;
    flags[i] = 0;
  }

  void _step(double kick) {
    final ax = _gx * _gravity * timeStep;
    final ay = _gy * _gravity * timeStep;
    for (var i = 0; i < _count; i++) {
      _lastX[i] = x[i];
      _lastY[i] = y[i];
      if (_isPinned(i)) {
        _lastVx[i] = vx[i];
        _lastVy[i] = vy[i];
        continue;
      }
      vx[i] += ax;
      vy[i] += ay;
      if (kick > 0 && _isSupported(i)) _kick(i, kick);
      _lastVx[i] = vx[i];
      _lastVy[i] = vy[i];
      x[i] += vx[i] * timeStep;
      y[i] += vy[i] * timeStep;
    }

    // Contacts move positions; velocities then follow what really moved, so
    // piles stay still instead of building up speed.
    _supportedNext.fillRange(0, _count, 0);
    _fillGrid();
    for (var iteration = 0; iteration < _iterations; iteration++) {
      _forEachNeighbour(_separatePair);
      _keepInside();
    }
    for (var i = 0; i < _count; i++) {
      if (_isPinned(i)) continue;
      vx[i] = (x[i] - _lastX[i]) / timeStep;
      vy[i] = (y[i] - _lastY[i]) / timeStep;
    }
    _forEachNeighbour(_bouncePair);
    _bounceWalls();

    for (var i = 0; i < _count; i++) {
      if (_isOnFloor(i)) _supportedNext[i] = 1;
    }
    final supported = _supported;
    _supported = _supportedNext;
    _supportedNext = supported;

    for (var i = 0; i < _count; i++) {
      final dx = x[i] - _lastX[i];
      final dy = y[i] - _lastY[i];
      angle[i] += (dx * _gy - dy * _gx) / radius[i];
    }
    _countRest();
  }

  /// Something moved the balls from outside: count the rest again.
  void _restartRest() {
    _restTime = 0;
    _restAnchored = false;
  }

  void _countRest() {
    if (_restAnchored) {
      const reach = _restSpeed * _restDuration;
      var moved = false;
      for (var i = 0; i < _count && !moved; i++) {
        final dx = x[i] - _restX[i];
        final dy = y[i] - _restY[i];
        moved = dx * dx + dy * dy > reach * reach;
      }
      if (!moved) {
        _restTime += timeStep;
        return;
      }
    }
    _restX.setRange(0, _count, x);
    _restY.setRange(0, _count, y);
    _restAnchored = true;
    _restTime = 0;
  }

  /// Throws ball [i] against gravity at [speed] × random[0.7, 1], keeping
  /// its motion along the floor.
  void _kick(int i, double speed) {
    final s = speed * (_minKick + (1 - _minKick) * _random.nextDouble());
    final along = vx[i] * _gy - vy[i] * _gx;
    vx[i] = along * _gy - _gx * s;
    vy[i] = -along * _gx - _gy * s;
  }

  /// Resting on the wall gravity points to, or on a pile that rests on it:
  /// the noise throws it. (Throwing only the balls on the wall would leave
  /// a pile still: the push is lost in it.)
  bool _isPinned(int i) => flags[i] & pinnedFlag != 0;

  /// Inverse mass in contacts: 0 (immovable) when pinned.
  double _weight(int i) => _isPinned(i) ? 0 : _inverseMass[i];

  bool _isSupported(int i) => _supported[i] == 1 || _isOnFloor(i);

  /// Hardly moving along gravity (before this step's contacts).
  bool _isStill(int i) =>
      (_lastVx[i] * _gx + _lastVy[i] * _gy).abs() <= _groundSpeed;

  bool _isOnFloor(int i) {
    final r = radius[i];
    return (_gy > 0.5 && _height - (y[i] + r) < _groundGap) &&
            vy[i] <= _groundSpeed ||
        (_gy < -0.5 && y[i] - r < _groundGap) && -vy[i] <= _groundSpeed ||
        (_gx > 0.5 && _width - (x[i] + r) < _groundGap) &&
            vx[i] <= _groundSpeed ||
        (_gx < -0.5 && x[i] - r < _groundGap) && -vx[i] <= _groundSpeed;
  }

  void _fillGrid() {
    _cells.fillRange(0, _cells.length, -1);
    for (var i = 0; i < _count; i++) {
      final cell = _cellOf(i);
      _next[i] = _cells[cell];
      _cells[cell] = i;
    }
  }

  int _cellOf(int i) {
    final column = (x[i] / _cellSize).floor().clamp(0, _columns - 1);
    final row = (y[i] / _cellSize).floor().clamp(0, _rows - 1);
    return row * _columns + column;
  }

  /// Calls [pair] once for every two balls in the same or touching cells.
  void _forEachNeighbour(void Function(int i, int j) pair) {
    for (var i = 0; i < _count; i++) {
      final cell = _cellOf(i);
      final column = cell % _columns;
      final row = cell ~/ _columns;
      final lastRow = math.min(_rows - 1, row + 1);
      final lastColumn = math.min(_columns - 1, column + 1);
      for (var r = math.max(0, row - 1); r <= lastRow; r++) {
        for (var c = math.max(0, column - 1); c <= lastColumn; c++) {
          for (var j = _cells[r * _columns + c]; j != -1; j = _next[j]) {
            if (j > i) pair(i, j);
          }
        }
      }
    }
  }

  /// Pushes two overlapping balls apart, the lighter one more.
  void _separate(int i, int j) {
    final dx = x[j] - x[i];
    final dy = y[j] - y[i];
    final reach = radius[i] + radius[j];
    final distanceSquared = dx * dx + dy * dy;
    if (distanceSquared >= reach * reach) return;

    final wi = _weight(i);
    final wj = _weight(j);
    // Two pinned balls: nobody can give way.
    if (wi + wj == 0) return;
    final distance = math.sqrt(distanceSquared);
    final nx = distance > 1e-9 ? dx / distance : 1.0;
    final ny = distance > 1e-9 ? dy / distance : 0.0;
    final below = nx * _gx + ny * _gy;
    if (below > 0.5 && _supported[j] == 1 && _isStill(i)) {
      _supportedNext[i] = 1;
    } else if (below < -0.5 && _supported[i] == 1 && _isStill(j)) {
      _supportedNext[j] = 1;
    }
    final push = (reach - distance) * _positionCorrection / (wi + wj);
    x[i] -= nx * push * wi;
    y[i] -= ny * push * wi;
    x[j] += nx * push * wj;
    y[j] += ny * push * wj;
  }

  void _keepInside() {
    for (var i = 0; i < _count; i++) {
      final r = radius[i];
      x[i] = _clamp(x[i], r, _width - r);
      y[i] = _clamp(y[i], r, _height - r);
    }
  }

  /// Two balls that met fast enough bounce off with the restitution.
  void _bounceBalls(int i, int j) {
    final dx = x[j] - x[i];
    final dy = y[j] - y[i];
    final reach = radius[i] + radius[j] + _contactSlop;
    final distanceSquared = dx * dx + dy * dy;
    if (distanceSquared >= reach * reach || distanceSquared < 1e-18) return;

    final distance = math.sqrt(distanceSquared);
    final nx = dx / distance;
    final ny = dy / distance;
    final before =
        (_lastVx[j] - _lastVx[i]) * nx + (_lastVy[j] - _lastVy[i]) * ny;
    if (-before <= _restingContactSpeed) return;
    final wi = _weight(i);
    final wj = _weight(j);
    if (wi + wj == 0) return;
    final now = (vx[j] - vx[i]) * nx + (vy[j] - vy[i]) * ny;
    final change = (-_restitution(_ballRestitution) * before - now) / (wi + wj);
    vx[i] -= change * wi * nx;
    vy[i] -= change * wi * ny;
    vx[j] += change * wj * nx;
    vy[j] += change * wj * ny;
  }

  /// Balls that hit a wall fast enough bounce; the wall gravity points to
  /// also slows down their motion along it.
  void _bounceWalls() {
    final restitution = _restitution(_wallRestitution);
    for (var i = 0; i < _count; i++) {
      if (_isPinned(i)) continue;
      final r = radius[i];
      if (x[i] <= r + _contactSlop) {
        vx[i] = _wallBounce(_lastVx[i], vx[i], -1, restitution);
        if (_gx < -0.5) vy[i] *= _floorFriction;
      } else if (x[i] >= _width - r - _contactSlop) {
        vx[i] = _wallBounce(_lastVx[i], vx[i], 1, restitution);
        if (_gx > 0.5) vy[i] *= _floorFriction;
      }
      if (y[i] <= r + _contactSlop) {
        vy[i] = _wallBounce(_lastVy[i], vy[i], -1, restitution);
        if (_gy < -0.5) vx[i] *= _floorFriction;
      } else if (y[i] >= _height - r - _contactSlop) {
        vy[i] = _wallBounce(_lastVy[i], vy[i], 1, restitution);
        if (_gy > 0.5) vx[i] *= _floorFriction;
      }
    }
  }

  /// Velocity across a wall on the [side] (−1 low, +1 high) after a step
  /// that arrived with [before] and moved like [now].
  static double _wallBounce(
    double before,
    double now,
    double side,
    double restitution,
  ) {
    final into = before * side;
    if (into <= _restingContactSpeed) return now;
    return -before * restitution;
  }

  double _restitution(double normal) =>
      reducedMotion ? _reducedRestitution : normal;

  static double _clamp(double value, double min, double max) =>
      max < min ? min : value.clamp(min, max);
}
