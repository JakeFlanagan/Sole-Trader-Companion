import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/remote/api_client.dart';
import 'package:stc_frontend_flutter/data/remote/api_config.dart';

void main() {
  test('baseUrlProvider defaults to defaultApiBaseUrl', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(baseUrlProvider), defaultApiBaseUrl);
  });

  test('apiClientProvider builds its Dio with baseUrlProvider\'s current value', () {
    final container = ProviderContainer(
      overrides: [baseUrlProvider.overrideWith((ref) => 'https://custom.example.com/api/v1')],
    );
    addTearDown(container.dispose);

    expect(container.read(apiClientProvider).options.baseUrl, 'https://custom.example.com/api/v1');
  });

  test('changing baseUrlProvider at runtime rebuilds apiClientProvider with the new base URL', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(apiClientProvider).options.baseUrl, defaultApiBaseUrl);

    container.read(baseUrlProvider.notifier).state = 'https://changed.example.com/api/v1';

    expect(container.read(apiClientProvider).options.baseUrl, 'https://changed.example.com/api/v1');
  });
}
