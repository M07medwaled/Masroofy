import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void showAppMessage(BuildContext context, String message, {bool isError = true}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? const Color(0xFFE5484D) : const Color(0xFF0F766E),
        behavior: SnackBarBehavior.floating,
      ),
    );
}

/// Turns any thrown error into a message safe to show the user.
String authErrorMessage(Object e) {
  if (e is AuthException) return e.message;
  return 'Something went wrong. Check your connection and try again.';
}

String dbErrorMessage(Object e) {
  if (e is PostgrestException) {
    final m = e.message;
    if (m.contains('cannot change type')) {
      return "Can't change the type: this category has transactions.";
    }
    if (m.contains('must match category type')) {
      return 'Select a category of the same type.';
    }
    if (m.contains('category not found')) return 'This category no longer exists.';
    if (e.code == '23514') return 'Invalid value. Check the amount or color.';
    if (e.code == '23505') return 'A category with this name already exists.';
    return m;
  }
  if (e is AuthException) return e.message;
  return 'Something went wrong. Check your connection and try again.';
}