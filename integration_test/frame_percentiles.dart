import 'dart:ui';

/// Build, raster and total times of [timings] in ms (p50, p90, p99, max)
/// and how many frames went over 16.7 ms (60 fps): the report of the
/// performance tests.
Map<String, Object> framePercentiles(List<FrameTiming> timings) {
  double ms(Duration d) => d.inMicroseconds / 1000;
  List<double> sorted(Iterable<double> values) => values.toList()..sort();
  double at(List<double> values, double p) =>
      values[((values.length - 1) * p).round()];
  Map<String, double> summary(List<double> values) => {
    'p50': at(values, 0.5),
    'p90': at(values, 0.9),
    'p99': at(values, 0.99),
    'max': values.last,
  };

  final build = sorted(timings.map((t) => ms(t.buildDuration)));
  final raster = sorted(timings.map((t) => ms(t.rasterDuration)));
  final total = sorted(timings.map((t) => ms(t.totalSpan)));
  return {
    'frames': timings.length,
    'build': summary(build),
    'raster': summary(raster),
    'total': summary(total),
    'framesOver16.7ms': total.where((t) => t > 1000 / 60).length,
  };
}
