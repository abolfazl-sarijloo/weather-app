import 'package:flutter/material.dart';

/// حالتی که دریافت اطلاعات هوا با خطا روبه‌رو شده است.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.onRetry});

  /// وقتی کاربر دکمه «تلاش دوباره» را بزند صدا زده می‌شود.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, size: 72, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text(
              'دریافت اطلاعات هوا ممکن نشد',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'اینترنت خود را بررسی کنید و دوباره تلاش کنید.',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('تلاش دوباره'),
            ),
          ],
        ),
      ),
    );
  }
}
