/// A clock the test moves by hand: seconds since it was created.
class FakeClock {
  double seconds = 0;

  void advance(double by) => seconds += by;

  double call() => seconds;
}
