import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/remote/api_exception.dart';
import '../theme.dart';

/// Renders one [AsyncValue] as content, a spinner, or an error with a
/// Retry button.
///
/// The error case is the reason this exists rather than a `.when` at each
/// call site. This console has no offline story on purpose (see
/// `admin_repository.dart`), so failures are visible rather than papered
/// over, and a screen showing nothing needs to say WHY it is showing
/// nothing - "Admin access required" and "Could not reach the server" send
/// an operator to two completely different places.
class AsyncSection<T> extends StatelessWidget {
  const AsyncSection({
    super.key,
    required this.value,
    required this.onRetry,
    required this.builder,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(BuildContext context, T data) builder;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: (data) => builder(context, data),
      loading: () => const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => _ErrorPanel(error: error, onRetry: onRetry),
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  /// A 403 here means the signed-in account is authenticated but not an
  /// administrator - worth saying in those words, because the fix is a
  /// different account, not a retry.
  (String, String) get _wording {
    if (error is ApiException) {
      final api = error as ApiException;
      if (api.statusCode == 403) {
        return ('Not an administrator', 'This account cannot see admin data. Sign in with an admin account.');
      }
      return ('Request failed', api.message);
    }
    return ('Something went wrong', error.toString());
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final (title, detail) = _wording;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, color: colors.red, size: 32),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.t2),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            key: const Key('async-retry'),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
