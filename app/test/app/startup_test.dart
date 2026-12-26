import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/local/server_config_storage.dart';
import 'package:stc_frontend_flutter/data/remote/api_client.dart';
import 'package:stc_frontend_flutter/data/remote/api_config.dart';

// main() reads any previously-saved server URL and, if present, overrides
// baseUrlProvider with it before runApp - that's the whole "switch servers,
// no restart needed" startup seam. main() itself can't be tested directly
// (it calls runApp with no return value), so this test replicates exactly
// those few lines against a ProviderContainer instead of a real app, and
// checks the effect they're meant to have: apiClientProvider's Dio picks up
// the stored URL as its baseUrl.
void main() {
  test('a stored base URL is applied as the baseUrlProvider override used to build Dio', () async {
    FlutterSecureStorage.setMockInitialValues({});
    const storedUrl = 'https://stored.example.com/api/v1';
    await SecureServerConfigStorage().saveBaseUrl(storedUrl);

    final storedBaseUrl = await SecureServerConfigStorage().readBaseUrl();

    final container = ProviderContainer(
      overrides: [
        if (storedBaseUrl != null) baseUrlProvider.overrideWith((ref) => storedBaseUrl),
      ],
    );
    addTearDown(container.dispose);

    final dio = container.read(apiClientProvider);

    expect(dio.options.baseUrl, storedUrl);
  });

  test('no stored base URL leaves baseUrlProvider at its default', () async {
    FlutterSecureStorage.setMockInitialValues({});

    final storedBaseUrl = await SecureServerConfigStorage().readBaseUrl();
    expect(storedBaseUrl, isNull);

    final container = ProviderContainer(
      overrides: [
        if (storedBaseUrl != null) baseUrlProvider.overrideWith((ref) => storedBaseUrl),
      ],
    );
    addTearDown(container.dispose);

    final dio = container.read(apiClientProvider);

    expect(dio.options.baseUrl, defaultApiBaseUrl);
  });
}
