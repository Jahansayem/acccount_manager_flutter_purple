import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Global error handler for user-friendly error messages
class ErrorHandler {
  /// Convert technical errors into user-friendly messages
  static String getErrorMessage(dynamic error) {
    if (error is PostgrestException) {
      switch (error.code) {
        case '23505':
          return 'This item already exists. Please choose a different name.';
        case '42501':
          return 'You don\'t have permission to perform this action.';
        case 'PGRST301':
          return 'Connection timeout. Please check your internet connection.';
        default:
          return 'Database error occurred. Please try again.';
      }
    }
    
    if (error is AuthException) {
      switch (error.message) {
        case 'Invalid login credentials':
          return 'Incorrect email or password. Please try again.';
        case 'Email not confirmed':
          return 'Please confirm your email address before signing in.';
        case 'User already registered':
          return 'An account with this email already exists.';
        default:
          return 'Authentication failed. Please try again.';
      }
    }

    // Network-related errors
    final errorStr = error.toString().toLowerCase();
    if (errorStr.contains('socket') || errorStr.contains('network') || errorStr.contains('connection')) {
      return 'No internet connection. Please check your network and try again.';
    }
    
    if (errorStr.contains('timeout')) {
      return 'Request timed out. Please try again.';
    }
    
    if (errorStr.contains('failed host lookup') || errorStr.contains('dns')) {
      return 'Unable to connect to server. Please check your internet connection.';
    }

    // Generic fallback with helpful context
    return 'Something went wrong. Please try again in a moment.';
  }

  /// Show user-friendly error snackbar
  static void showError(BuildContext context, dynamic error) {
    final message = getErrorMessage(error);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red[700],
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'DISMISS',
          textColor: Colors.white70,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  /// Show success message
  static void showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green[700],
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Show loading indicator with custom message
  static void showLoading(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Hide loading indicator
  static void hideLoading(BuildContext context) {
    Navigator.of(context).pop();
  }
}