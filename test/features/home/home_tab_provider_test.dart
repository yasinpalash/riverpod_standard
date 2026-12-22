import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neos_finance/features/home/presentation/providers/home_tab_provider.dart';

void main() {
  test(
    'tab resets to Home once the shell is gone (sign out, sign in)',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final sub = container.listen(homeTabProvider, (_, _) {});
      container.read(homeTabProvider.notifier).select(HomeTab.more);
      expect(container.read(homeTabProvider), HomeTab.more);

      sub.close(); // the shell leaves the tree
      await Future<void>.delayed(Duration.zero);

      expect(container.read(homeTabProvider), HomeTab.home);
    },
  );
}
