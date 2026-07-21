import 'package:flutter/material.dart';
import '../../../core/errors/error_handler.dart';

class AppErrorDialog extends StatelessWidget {
  final AppError error;
  final VoidCallback? onRetry;
  final VoidCallback? onDismiss;

  const AppErrorDialog({
    super.key,
    required this.error,
    this.onRetry,
    this.onDismiss,
  });

  static Future<void> show(
    BuildContext context, {
    required AppError error,
    VoidCallback? onRetry,
    VoidCallback? onDismiss,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => AppErrorDialog(
        error: error,
        onRetry: onRetry,
        onDismiss: onDismiss,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = _ErrorStyle.forCategory(error.category);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: style.backgroundColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                style.icon,
                size: 40,
                color: style.iconColor,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              error.title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: style.titleColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              error.message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            if (error.details != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  error.details!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.5),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                if (onRetry != null && error.canRetry) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onDismiss?.call();
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Dismiss'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onRetry?.call();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: style.buttonColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text('Retry'),
                    ),
                  ),
                ] else ...[
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onDismiss?.call();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: style.buttonColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text('OK'),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorStyle {
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final Color titleColor;
  final Color buttonColor;

  const _ErrorStyle({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.titleColor,
    required this.buttonColor,
  });

  static _ErrorStyle forCategory(ErrorCategory category) {
    switch (category) {
      case ErrorCategory.firebase:
        return _ErrorStyle(
          icon: Icons.cloud_off_rounded,
          iconColor: Colors.orange.shade700,
          backgroundColor: Colors.orange.shade50,
          titleColor: Colors.orange.shade900,
          buttonColor: Colors.orange.shade700,
        );
      case ErrorCategory.network:
        return _ErrorStyle(
          icon: Icons.wifi_off_rounded,
          iconColor: Colors.blue.shade700,
          backgroundColor: Colors.blue.shade50,
          titleColor: Colors.blue.shade900,
          buttonColor: Colors.blue.shade700,
        );
      case ErrorCategory.validation:
        return _ErrorStyle(
          icon: Icons.rule_rounded,
          iconColor: Colors.amber.shade700,
          backgroundColor: Colors.amber.shade50,
          titleColor: Colors.amber.shade900,
          buttonColor: Colors.amber.shade700,
        );
      case ErrorCategory.permission:
        return _ErrorStyle(
          icon: Icons.lock_rounded,
          iconColor: Colors.red.shade700,
          backgroundColor: Colors.red.shade50,
          titleColor: Colors.red.shade900,
          buttonColor: Colors.red.shade700,
        );
      case ErrorCategory.timeout:
        return _ErrorStyle(
          icon: Icons.hourglass_bottom_rounded,
          iconColor: Colors.purple.shade700,
          backgroundColor: Colors.purple.shade50,
          titleColor: Colors.purple.shade900,
          buttonColor: Colors.purple.shade700,
        );
      case ErrorCategory.storage:
        return _ErrorStyle(
          icon: Icons.storage_rounded,
          iconColor: Colors.teal.shade700,
          backgroundColor: Colors.teal.shade50,
          titleColor: Colors.teal.shade900,
          buttonColor: Colors.teal.shade700,
        );
      case ErrorCategory.unknown:
        return _ErrorStyle(
          icon: Icons.error_outline_rounded,
          iconColor: Colors.grey.shade700,
          backgroundColor: Colors.grey.shade100,
          titleColor: Colors.grey.shade900,
          buttonColor: Colors.grey.shade700,
        );
    }
  }
}
