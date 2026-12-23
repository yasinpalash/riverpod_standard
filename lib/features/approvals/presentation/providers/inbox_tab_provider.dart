import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/features/approvals/presentation/screens/inbox_screen.dart';

/// The Inbox tab for the signed-in shell. Features reach each other only
/// through providers, so the shell reads the screen here.
final inboxTabProvider = Provider<Widget>((ref) => const InboxScreen());
