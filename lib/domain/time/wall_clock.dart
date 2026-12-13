/// The wall clock in seconds (since the Unix epoch).
///
/// Unlike a stopwatch, it keeps going while the device sleeps (iOS and
/// Android stop the monotonic clock then): a countdown that comes back from
/// a locked screen shows the right time left (plan 012, HU-01).
double wallClock() =>
    DateTime.now().microsecondsSinceEpoch / Duration.microsecondsPerSecond;
