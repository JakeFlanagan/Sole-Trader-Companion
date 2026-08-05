/// Resolves the on-disk sqlite file path for a given account, on platforms
/// that have a filesystem. Not called on web - see [native_db_path_stub.dart].
library;

export 'native_db_path_stub.dart'
    if (dart.library.io) 'native_db_path_io.dart';
