/// Mirrors `SUB_STATUSES` in `stc-old-frontend/static/js/state.js` - the
/// valid sub-statuses for each primary status, and the order they show in
/// the Item Editor's Sub-status dropdown.
const subStatuses = <String, List<String>>{
  'List': ['Draft', 'Ready to list', 'Active', 'Reduced', 'Relisted'],
  'Sold': ['Needs Shipping', 'Shipped', 'At collection point', 'Pending payment', 'Paid'],
  'Return': ['Label sent', 'In transit', 'Returned', 'Lost in transit', 'Defaulted'],
  'Refund': ['Partial refund', 'Item lost', 'Item damaged', 'Cancelled by seller', 'Cancelled by buyer'],
};

const primaryStatuses = ['List', 'Sold', 'Return', 'Refund'];

const _defaultConfiguredPlatforms = ['Vinted', 'eBay', 'Facebook'];

/// Platforms an item can be listed/sold on - keyed off Settings' configured
/// platform fees (falls back to a sane default set before Settings has
/// loaded), plus "Other" for anything that doesn't fit a real configured
/// platform. Mirrors `platformChoices()` in state.js.
List<String> platformChoices(Iterable<String> configuredPlatforms) {
  final keys = configuredPlatforms.toList();
  return [...(keys.isNotEmpty ? keys : _defaultConfiguredPlatforms), 'Other'];
}

/// Whether an item is still somewhere before shipping out: still being
/// listed, or sold but not yet shipped - mirrors `isPreShip()` in
/// format.js. Gates the Packed/Has photos checkboxes, which stop being
/// useful once a package has actually gone out the door.
bool isPreShip(String primaryStatus, String subStatus) {
  return primaryStatus == 'List' || (primaryStatus == 'Sold' && subStatus == 'Needs Shipping');
}

/// The "happy path" sub-status sequence for each primary status that has a
/// linear pipeline - mirrors `PIPELINE_LIST`/`PIPELINE_SOLD`/`PIPELINE_RETURN`
/// in state.js. Used to draw the segmented pipeline bar and to know what
/// "advance" (the Inventory row's one-click next-step button) means.
const pipelineList = ['Draft', 'Ready to list', 'Active', 'Reduced'];
const pipelineSold = ['Needs Shipping', 'Shipped', 'At collection point', 'Pending payment', 'Paid'];
const pipelineReturn = ['Label sent', 'In transit', 'Returned'];

List<String>? pipelineFor(String primaryStatus) {
  switch (primaryStatus) {
    case 'List':
      return pipelineList;
    case 'Sold':
      return pipelineSold;
    case 'Return':
      return pipelineReturn;
    default:
      return null;
  }
}

enum PipelineSegmentState { done, current, upcoming }

/// The segmented pipeline bar's per-segment state for (`primaryStatus`,
/// `subStatus`) - mirrors `pipelineHTML()`/`pipelineBar()` in format.js.
/// Empty for Refund (no linear pipeline) or a Return branch endpoint
/// (Lost in transit/Defaulted - not part of the happy path).
List<PipelineSegmentState> pipelineSegments(String primaryStatus, String subStatus) {
  final sequence = pipelineFor(primaryStatus);
  if (sequence == null) return const [];
  final idx = sequence.indexOf(subStatus);
  if (idx == -1) return const [];
  return [
    for (var i = 0; i < sequence.length; i++)
      i < idx
          ? PipelineSegmentState.done
          : i == idx
              ? PipelineSegmentState.current
              : PipelineSegmentState.upcoming,
  ];
}

/// Whether the Inventory row's one-click "Advance" button should show -
/// mirrors `canAdvance()` in inventory.js: true iff `primaryStatus` has a
/// linear chain and `subStatus` isn't already its last step.
bool canAdvance(String primaryStatus, String subStatus) {
  final chain = pipelineFor(primaryStatus);
  if (chain == null) return false;
  final idx = chain.indexOf(subStatus);
  return idx != -1 && idx < chain.length - 1;
}

/// Semantic color key for the status badge - mirrors `badgeClass()` in
/// format.js. One of 'green'/'amber'/'cyan'/'red'/'gray'/'purple'; callers
/// map this onto their own [AppColors] instance.
String badgeColorKey(String primaryStatus, String subStatus) {
  if (primaryStatus == 'Sold' && subStatus == 'Paid') return 'green';
  if (primaryStatus == 'Sold' && subStatus == 'Pending payment') return 'amber';
  if (primaryStatus == 'Sold') return 'cyan';
  if (primaryStatus == 'List') {
    if (subStatus == 'Draft' || subStatus == 'Ready to list') return 'gray';
    return 'purple';
  }
  if (primaryStatus == 'Return') {
    if (subStatus == 'Returned') return 'cyan';
    if (subStatus == 'Lost in transit' || subStatus == 'Defaulted') return 'red';
    return 'amber';
  }
  if (primaryStatus == 'Refund') return 'red';
  return 'gray';
}

/// The exact moment a due date (`status_date`) counts as passed - mirrors
/// `dueDeadline()` in format.js. A date-only value ("YYYY-MM-DD", no time
/// chosen) means "due sometime that day", so the deadline is the start of
/// the *next* day; a value with a time attached is used exactly. Returns
/// null for an empty value.
DateTime? dueDeadline(String statusDate) {
  if (statusDate.isEmpty) return null;
  if (statusDate.length <= 10) {
    final date = DateTime.tryParse(statusDate);
    return date?.add(const Duration(days: 1));
  }
  return DateTime.tryParse(statusDate.replaceFirst(' ', 'T'));
}

/// "Xh Ym" time remaining until [closesAt], or null if it's already passed -
/// mirrors `countdownText()` in format.js.
String? countdownText(DateTime closesAt) {
  final diff = closesAt.difference(DateTime.now());
  if (diff.isNegative || diff == Duration.zero) return null;
  final hours = diff.inHours;
  final minutes = diff.inMinutes.remainder(60);
  return '${hours}h ${minutes}m';
}
