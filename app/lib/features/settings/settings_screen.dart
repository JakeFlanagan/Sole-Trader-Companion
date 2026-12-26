import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_scaffold.dart';
import '../../app/palette.dart';
import '../../app/theme_repository.dart';
import '../../app/widgets/responsive.dart';
import '../../data/remote/api_config.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../domain/app_settings.dart';
import '../../app/logout_guard.dart';
import '../connection/connection_dialog.dart';

/// Personal sellers pay eBay nothing (eBay charges their buyer a Buyer
/// Protection Fee instead); business sellers pay eBay's Final Value Fee.
/// Mirrors `ACCOUNT_TYPE_EBAY_FEE` in `stc-old-frontend/static/js/settings.js`.
const _accountTypeEbayFee = {
  'personal': {
    'percent': 0.0,
    'fixed': 0.0,
    'note':
        'Private seller - eBay charges the buyer a Buyer Protection Fee instead, you keep 100%.',
  },
  'business': {
    'percent': 12.8,
    'fixed': 0.40,
    'note': 'Business seller Final Value Fee, deducted from seller payout.',
  },
};

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _editConnection(BuildContext context, WidgetRef ref) async {
    // Saving a new server logs out, which wipes this device's copy. Check
    // for unsynced changes now, while the old server is still the one
    // they'd sync to, and only interrupt if something would be lost.
    final ok = await confirmLogout(
      context,
      ref,
      title: 'Change server?',
      message: 'Changing server logs you out of this one.',
      confirmLabel: 'Continue',
      alwaysAsk: false,
    );
    if (!ok || !context.mounted) return;
    final saved = await showConnectionDialog(context, ref);
    // A saved URL may point at a different server with different
    // accounts/data - nothing about the current session is guaranteed
    // valid against it, so log out and let the router's redirect send the
    // user back to /login (which will show the new URL in its footer).
    if (saved) {
      await ref.read(authRepositoryProvider.notifier).logout();
    }
  }

  Future<void> _setPalette(WidgetRef ref, String key) async {
    await ref.read(themeStorageProvider).savePaletteKey(key);
    ref.read(themePaletteKeyProvider.notifier).state = key;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final baseUrl = ref.watch(baseUrlProvider);
    final settingsAsync = ref.watch(settingsRepositoryProvider);
    final activePaletteKey = ref.watch(themePaletteKeyProvider);

    return AppScaffold(
      body: BoundedContent(
        width: ContentWidth.narrow,
        child: ListView(
          children: [
            ListTile(
              key: const Key('settings-connection-tile'),
              leading: const Icon(Icons.dns_outlined),
              title: const Text('Server connection'),
              subtitle: Text(serverInputFromUrl(baseUrl)),
              trailing: TextButton(
                key: const Key('settings-connection-edit-button'),
                onPressed: () => _editConnection(context, ref),
                child: const Text('Edit'),
              ),
            ),
            const Divider(),
            ExpansionTile(
              key: const Key('settings-section-theme'),
              title: const Text('THEME'),
              initiallyExpanded: true,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final entry in appPalettes.entries)
                        _ThemePresetButton(
                          key: Key('settings-theme-${entry.key}'),
                          palette: entry.value,
                          selected: entry.key == activePaletteKey,
                          onTap: () => _setPalette(ref, entry.key),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(),
            settingsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.all(16),
                child: Text('$error'),
              ),
              data: (settings) => _SettingsSections(settings: settings),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSections extends ConsumerStatefulWidget {
  const _SettingsSections({required this.settings});
  final AppSettings settings;

  @override
  ConsumerState<_SettingsSections> createState() => _SettingsSectionsState();
}

class _SettingsSectionsState extends ConsumerState<_SettingsSections> {
  late final _currencyController = TextEditingController(
    text: widget.settings.currencySymbol,
  );
  late final _deadstockDaysController = TextEditingController(
    text: '${widget.settings.deadstockDays}',
  );
  late bool _deadstockEnabled = widget.settings.deadstockEnabled;
  late String _accountType = widget.settings.accountType;
  late Map<String, Map<String, dynamic>> _platformFees = {
    for (final e in widget.settings.platformFees.entries) e.key: {...e.value},
  };
  late final Map<String, Map<String, double>> _shippingRates = {
    for (final e in widget.settings.shippingRates.entries) e.key: {...e.value},
  };

  @override
  void dispose() {
    _currencyController.dispose();
    _deadstockDaysController.dispose();
    super.dispose();
  }

  void _setAccountType(String type) {
    setState(() {
      _accountType = type;
      final preset = _accountTypeEbayFee[type]!;
      _platformFees = {
        ..._platformFees,
        'eBay': {...?_platformFees['eBay'], ...preset},
      };
    });
  }

  Future<void> _save() async {
    final pfees = {..._platformFees};
    pfees['eBay'] = {...?pfees['eBay'], ..._accountTypeEbayFee[_accountType]!};
    if (pfees['Vinted'] != null) {
      pfees['Vinted'] = {...pfees['Vinted']!, 'percent': 0.0, 'fixed': 0.0};
    }

    await ref.read(settingsRepositoryProvider.notifier).save({
      'currency_symbol': _currencyController.text.trim().isEmpty
          ? '£'
          : _currencyController.text.trim(),
      'deadstock_enabled': _deadstockEnabled,
      'deadstock_days': int.tryParse(_deadstockDaysController.text) ?? 14,
      'account_type': _accountType,
      'platform_fees': pfees,
      'shipping_rates': _shippingRates,
    });
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Settings saved.')));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ExpansionTile(
          key: const Key('settings-section-thresholds'),
          title: const Text('THRESHOLDS'),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: TextField(
                key: const Key('settings-currency-symbol-field'),
                controller: _currencyController,
                decoration: const InputDecoration(
                  labelText: 'Currency symbol',
                  counterText: '',
                ),
                maxLength: 3,
              ),
            ),
            SwitchListTile(
              key: const Key('settings-deadstock-enabled-switch'),
              title: const Text('Alert on stale listings'),
              value: _deadstockEnabled,
              onChanged: (v) => setState(() => _deadstockEnabled = v),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: TextField(
                key: const Key('settings-deadstock-days-field'),
                controller: _deadstockDaysController,
                enabled: _deadstockEnabled,
                decoration: const InputDecoration(
                  labelText: 'Alert after (days)',
                ),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const Divider(),
        ExpansionTile(
          key: const Key('settings-section-platform'),
          title: const Text('PLATFORM MANAGEMENT'),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('settings-account-type-personal'),
                      onPressed: () => _setAccountType('personal'),
                      style: _accountType == 'personal'
                          ? OutlinedButton.styleFrom(
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.primaryContainer,
                            )
                          : null,
                      child: const Text('Personal seller'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('settings-account-type-business'),
                      onPressed: () => _setAccountType('business'),
                      style: _accountType == 'business'
                          ? OutlinedButton.styleFrom(
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.primaryContainer,
                            )
                          : null,
                      child: const Text('Business seller'),
                    ),
                  ),
                ],
              ),
            ),
            for (final platform in _platformFees.keys)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    SizedBox(width: 80, child: Text(platform)),
                    Expanded(
                      child: TextFormField(
                        key: Key('settings-pfee-percent-$platform'),
                        initialValue:
                            '${_platformFees[platform]!['percent'] ?? 0}',
                        enabled:
                            !(platform == 'Vinted' ||
                                (platform == 'eBay' &&
                                    _accountType != 'business')),
                        decoration: const InputDecoration(labelText: 'Percent'),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (v) => _platformFees[platform]!['percent'] =
                            double.tryParse(v) ?? 0,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        key: Key('settings-pfee-fixed-$platform'),
                        initialValue:
                            '${_platformFees[platform]!['fixed'] ?? 0}',
                        enabled:
                            !(platform == 'Vinted' ||
                                (platform == 'eBay' &&
                                    _accountType != 'business')),
                        decoration: const InputDecoration(labelText: 'Fixed'),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (v) => _platformFees[platform]!['fixed'] =
                            double.tryParse(v) ?? 0,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
        const Divider(),
        ExpansionTile(
          key: const Key('settings-section-shipping'),
          title: const Text('DELIVERY RATES'),
          children: [
            for (final carrier in _shippingRates.keys) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text(
                  carrier,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              for (final size in _shippingRates[carrier]!.keys)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 2),
                  child: Row(
                    children: [
                      Expanded(child: Text(size)),
                      SizedBox(
                        width: 120,
                        child: TextFormField(
                          key: Key('settings-rate-$carrier-$size'),
                          initialValue: '${_shippingRates[carrier]![size]}',
                          decoration: const InputDecoration(isDense: true),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (v) => _shippingRates[carrier]![size] =
                              double.tryParse(v) ?? 0,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 8),
          ],
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            key: const Key('settings-save-button'),
            onPressed: _save,
            child: const Text('Save settings'),
          ),
        ),
      ],
    );
  }
}

/// One theme preset swatch button - painted with that preset's own colors
/// (not the currently-active theme's), so it previews correctly regardless
/// of which preset is active. Mirrors `.theme-preset-btn` in
/// `stc-old-frontend/static/style.css`.
class _ThemePresetButton extends StatelessWidget {
  const _ThemePresetButton({
    super.key,
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final AppPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: palette.bg2,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? palette.accent : palette.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: palette.accent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              palette.name,
              style: TextStyle(color: palette.t1, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
