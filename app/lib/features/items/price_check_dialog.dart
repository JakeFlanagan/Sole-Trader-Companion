import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// The "check prices" popup opened from an Inventory row's price link -
/// mirrors `openPriceCheck()` in `stc-old-frontend/static/js/editor.js`.
/// `{query}` in each link's URL is replaced with the URL-encoded item name.
Future<void> showPriceCheckDialog(
  BuildContext context, {
  required String itemName,
  required List<Map<String, dynamic>> priceCheckLinks,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Check prices'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(itemName, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          if (priceCheckLinks.isEmpty)
            const Text('No price-check links configured yet - add some in Settings.')
          else
            for (final link in priceCheckLinks)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      final url = (link['url'] as String? ?? '').replaceFirst('{query}', Uri.encodeComponent(itemName));
                      if (url.isNotEmpty) launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                      Navigator.of(context).pop();
                    },
                    child: Text(link['label'] as String? ?? ''),
                  ),
                ),
              ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
      ],
    ),
  );
}
