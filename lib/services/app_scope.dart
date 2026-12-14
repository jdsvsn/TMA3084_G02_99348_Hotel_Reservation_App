import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';

import 'ai_service.dart';
import 'hotel_repository.dart';

/// Hands the app's services down the widget tree, so screens can be tested
/// with fakes instead of real Firebase and Gemini.
class AppScope extends InheritedWidget {
  final FirebaseAuth auth;
  final HotelRepository hotels;
  final AiService ai;

  const AppScope({
    super.key,
    required this.auth,
    required this.hotels,
    required this.ai,
    required super.child,
  });

  static AppScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>();

  static AppScope of(BuildContext context) => maybeOf(context)!;

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      auth != oldWidget.auth ||
      hotels != oldWidget.hotels ||
      ai != oldWidget.ai;
}
