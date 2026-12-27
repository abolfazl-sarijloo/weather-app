import 'package:flutter/material.dart';

/// یکی از گزینه‌های صفحه‌ی تنظیمات؛ مثل یک دکمه‌ی رادیویی کار می‌کند:
/// از هر گروه فقط یک گزینه در یک زمان انتخاب‌شده است.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  final String title;

  /// الان انتخاب‌شده است یا نه.
  final bool isSelected;

  /// با لمس گزینه صدا زده می‌شود.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      leading: Icon(
        isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: isSelected ? theme.colorScheme.primary : null,
      ),
      title: Text(title),
      onTap: onTap,
    );
  }
}
