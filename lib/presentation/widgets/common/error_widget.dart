import 'package:flutter/material.dart';
import '../../../core/errors/error_handler.dart';

class CustomErrorWidget extends StatelessWidget {
  final String message;
  final AppError? error;
  final VoidCallback? onRetry;

  const CustomErrorWidget({
    super.key,
    required this.message,
    this.error,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = _WidgetStyle.forCategory(error?.category ?? ErrorCategory.unknown);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: style.backgroundColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                style.icon,
                size: 48,
                color: style.iconColor,
              ),
            ),
            const SizedBox(height: 24),
            if (error?.title != null)
              Text(
                error!.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: style.titleColor,
                ),
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null && (error?.canRetry ?? true)) ...[
              const SizedBox(height: 28),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 20),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: style.buttonColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _WidgetStyle {
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final Color titleColor;
  final Color buttonColor;

  const _WidgetStyle({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.titleColor,
    required this.buttonColor,
  });

  static _WidgetStyle forCategory(ErrorCategory category) {
    switch (category) {
      case ErrorCategory.firebase:
        return _WidgetStyle(
          icon: Icons.cloud_off_rounded,
          iconColor: Colors.orange.shade700,
          backgroundColor: Colors.orange.shade50,
          titleColor: Colors.orange.shade900,
          buttonColor: Colors.orange.shade700,
        );
      case ErrorCategory.network:
        return _WidgetStyle(
          icon: Icons.wifi_off_rounded,
          iconColor: Colors.blue.shade700,
          backgroundColor: Colors.blue.shade50,
          titleColor: Colors.blue.shade900,
          buttonColor: Colors.blue.shade700,
        );
      case ErrorCategory.validation:
        return _WidgetStyle(
          icon: Icons.rule_rounded,
          iconColor: Colors.amber.shade700,
          backgroundColor: Colors.amber.shade50,
          titleColor: Colors.amber.shade900,
          buttonColor: Colors.amber.shade700,
        );
      case ErrorCategory.permission:
        return _WidgetStyle(
          icon: Icons.lock_rounded,
          iconColor: Colors.red.shade700,
          backgroundColor: Colors.red.shade50,
          titleColor: Colors.red.shade900,
          buttonColor: Colors.red.shade700,
        );
      case ErrorCategory.timeout:
        return _WidgetStyle(
          icon: Icons.hourglass_bottom_rounded,
          iconColor: Colors.purple.shade700,
          backgroundColor: Colors.purple.shade50,
          titleColor: Colors.purple.shade900,
          buttonColor: Colors.purple.shade700,
        );
      case ErrorCategory.storage:
        return _WidgetStyle(
          icon: Icons.storage_rounded,
          iconColor: Colors.teal.shade700,
          backgroundColor: Colors.teal.shade50,
          titleColor: Colors.teal.shade900,
          buttonColor: Colors.teal.shade700,
        );
      case ErrorCategory.unknown:
        return _WidgetStyle(
          icon: Icons.error_outline_rounded,
          iconColor: Colors.grey.shade700,
          backgroundColor: Colors.grey.shade100,
          titleColor: Colors.grey.shade900,
          buttonColor: Colors.grey.shade700,
        );
    }
  }
}
