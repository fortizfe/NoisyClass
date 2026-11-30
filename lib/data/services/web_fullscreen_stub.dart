/// Not a browser: there is no page to put in full screen.
bool isWebFullscreenSupported() => false;

bool isWebFullscreen() => false;

Future<void> enterWebFullscreen() async =>
    throw UnsupportedError('Not a browser');

Future<void> exitWebFullscreen() async =>
    throw UnsupportedError('Not a browser');

Stream<bool> webFullscreenChanges() => const Stream.empty();
