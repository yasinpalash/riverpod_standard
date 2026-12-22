import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Primary tabs of the signed-in shell, in bottom-bar order (handoff:
/// Home, Inbox, My docs, Lookup, More).
enum HomeTab { home, inbox, myDocs, lookup, more }

class HomeTabNotifier extends Notifier<HomeTab> {
  @override
  HomeTab build() => HomeTab.home;

  void select(HomeTab tab) => state = tab;
}

/// Auto-disposed with the shell, so signing out and back in opens Home, not
/// the last tab of the previous session.
final homeTabProvider = NotifierProvider.autoDispose<HomeTabNotifier, HomeTab>(
  HomeTabNotifier.new,
);
