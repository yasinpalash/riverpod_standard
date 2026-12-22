import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:neos_finance/features/home/presentation/providers/state/home_notifier.dart';
import 'package:neos_finance/features/home/presentation/providers/state/home_state.dart';

final homeNotifierProvider =
    NotifierProvider.autoDispose<HomeNotifier, HomeState>(HomeNotifier.new);
