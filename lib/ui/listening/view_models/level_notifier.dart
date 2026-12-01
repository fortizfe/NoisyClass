import 'package:flutter/foundation.dart';

/// The noise level: unlike a [ValueNotifier], it tells its listeners about
/// every sample, also one equal to the last. A steady level (silence, or
/// loud noise that settles at exactly 100) is still time passing for the
/// alert (HU-03).
class LevelNotifier extends ChangeNotifier implements ValueListenable<double> {
  double _value = 0;

  @override
  double get value => _value;

  set value(double next) {
    _value = next;
    notifyListeners();
  }
}
