import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/widgets/adaptive_scaffold.dart';
import 'package:neos_finance/core/widgets/app_error_view.dart';
import 'package:neos_finance/l10n/l10n.dart';

/// Stand-in for a tab whose screens are not built yet.
class TabPlaceholder extends StatelessWidget {
  const TabPlaceholder({required this.title, required this.icon, super.key});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      appBar: AppBar(title: Text(title)),
      body: AppErrorView(
        title: context.l10n.comingSoon,
        message: context.l10n.comingSoonMessage,
        icon: icon,
        iconColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
