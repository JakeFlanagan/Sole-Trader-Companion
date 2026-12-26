/// Writes bytes to a path on platforms with a filesystem. Not called on
/// web - there, `FilePicker.saveFile`'s `bytes` argument triggers a browser
/// download directly and returns no writable path.
library;

export 'native_file_writer_stub.dart'
    if (dart.library.io) 'native_file_writer_io.dart';
