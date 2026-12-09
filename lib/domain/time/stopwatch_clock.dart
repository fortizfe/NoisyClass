/// A monotonic clock in seconds, from a stopwatch started now.
double Function() stopwatchClock() {
  final stopwatch = Stopwatch()..start();
  return () => stopwatch.elapsedMicroseconds / Duration.microsecondsPerSecond;
}
