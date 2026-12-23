import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:neos_finance/core/usecases/usecase.dart';
import 'package:neos_finance/features/home/di/home_di.dart';
import 'package:neos_finance/features/home/domain/entities/home_overview.dart';

/// Home overview (H01). An error is the [Failure] itself, so the screen can
/// show `l10n.failureMessage`. Refresh with `ref.refresh(...future)`.
final homeOverviewProvider = FutureProvider.autoDispose<HomeOverview>((
  ref,
) async {
  final result = await ref.watch(getHomeOverviewProvider)(const NoParams());
  return result.fold((failure) => throw failure, (overview) => overview);
});
