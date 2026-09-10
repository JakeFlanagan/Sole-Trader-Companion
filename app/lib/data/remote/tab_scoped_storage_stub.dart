/// Non-web fallback for [readTabScoped]/[writeTabScoped].
///
/// Desktop and mobile need no storage at all: each launch is its own
/// process, so an in-memory selection is already scoped to exactly the
/// thing a browser tab is. Doing nothing here is the correct behaviour,
/// not a gap - it leaves those platforms behaving exactly as they did
/// before any of this existed.
library;

String? readTabScoped(String key) => null;

void writeTabScoped(String key, String? value) {}
