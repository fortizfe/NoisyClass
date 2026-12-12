import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Assets in memory, counting how many times one is read.
class MemoryAssetBundle extends CachingAssetBundle {
  new(this._files);

  final Map<String, List<int>> _files;
  int loads = 0;

  @override
  Future<ByteData> load(String key) async {
    loads++;
    final bytes = _files[key];
    if (bytes == null) throw FlutterError('no asset $key');
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }
}
