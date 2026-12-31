import 'package:intl/intl.dart';

import '../config/app_config.dart';

String formatBdt(double? amount, {String locale = 'bn', String contactLabel = 'Contact for price'}) {
  if (amount == null) return contactLabel;
  final formatted = NumberFormat.decimalPattern(locale == 'bn' ? 'bn_BD' : 'en_US')
      .format(amount.round());
  return '৳ $formatted';
}

String resolveMediaUrl(String? url) {
  if (url == null || url.isEmpty) return '';
  if (url.startsWith('http://') || url.startsWith('https://')) return url;
  final clean = url.startsWith('/') ? url : '/$url';
  return '${AppConfig.apiOrigin}$clean';
}

String formatTimeAgo(String? iso, {String locale = 'bn'}) {
  if (iso == null || iso.isEmpty) return '';
  final dt = DateTime.tryParse(iso);
  if (dt == null) return '';
  final diff = DateTime.now().difference(dt);
  if (locale == 'bn') {
    if (diff.inMinutes < 1) return 'এইমাত্র';
    if (diff.inMinutes < 60) return '${diff.inMinutes} মিনিট আগে';
    if (diff.inHours < 24) return '${diff.inHours} ঘণ্টা আগে';
    return '${diff.inDays} দিন আগে';
  }
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  return '${diff.inDays}d ago';
}
