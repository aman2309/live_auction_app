import 'package:flutter/material.dart';
import '../../../core/errors/error_handler.dart';

class ErrorSnackBar {
  const ErrorSnackBar._();

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> show(
    BuildContext context, {
    required AppError error,
    VoidCallback? onRetry,
    Duration duration = const Duration(seconds: 4),
  }) {
    final style = _SnackBarStyle.forCategory(error.category);

    return ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        duration: duration,
        backgroundColor: style.backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        content: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(style.icon, size: 20, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    error.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    error.message,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        action: error.canRetry && onRetry != null
            ? SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: onRetry,
              )
            : null,
      ),
    );
  }

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSimple(
    BuildContext context, {
    required String message,
    bool isError = true,
    Duration duration = const Duration(seconds: 3),
  }) {
    return ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        duration: duration,
        backgroundColor: isError
            ? Theme.of(context).colorScheme.error
            : Colors.green.shade600,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

class _SnackBarStyle {
  final IconData icon;
  final Color backgroundColor;

  const _SnackBarStyle({required this.icon, required this.backgroundColor});

  static _SnackBarStyle forCategory(ErrorCategory category) {
    switch (category) {
      case ErrorCategory.firebase:
        return _SnackBarStyle(
          icon: Icons.cloud_off_rounded,
          backgroundColor: Colors.orange.shade800,
        );
      case ErrorCategory.network:
        return _SnackBarStyle(
          icon: Icons.wifi_off_rounded,
          backgroundColor: Colors.blue.shade800,
        );
      case ErrorCategory.validation:
        return _SnackBarStyle(
          icon: Icons.rule_rounded,
          backgroundColor: Colors.amber.shade800,
        );
      case ErrorCategory.permission:
        return _SnackBarStyle(
          icon: Icons.lock_rounded,
          backgroundColor: Colors.red.shade800,
        );
      case ErrorCategory.timeout:
        return _SnackBarStyle(
          icon: Icons.hourglass_bottom_rounded,
          backgroundColor: Colors.purple.shade800,
        );
      case ErrorCategory.storage:
        return _SnackBarStyle(
          icon: Icons.storage_rounded,
          backgroundColor: Colors.teal.shade800,
        );
      case ErrorCategory.unknown:
        return _SnackBarStyle(
          icon: Icons.error_outline_rounded,
          backgroundColor: Colors.grey.shade800,
        );
    }
  }
}
