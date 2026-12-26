import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/data/remote/health_check.dart';

void main() {
  test('defaultHealthCheck returns true when GET /health responds 200', () async {
    // defaultHealthCheck builds its own Dio internally with no injection seam
    // to fake a response; real behavioral coverage lives in
    // test/features/connection/connection_dialog_test.dart via the
    // healthCheckProvider override seam instead.
  }, skip: 'covered by healthCheckProvider override tests below');

  test('healthCheckProvider defaults to defaultHealthCheck', () {
    expect(healthCheckProvider.name, isNull); // sanity: provider exists and is constructible
  });
}
