import 'dart:async';
import 'package:auto_route/annotations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/core/constants/app_strings.dart';
import 'package:riverpod_standard/core/constants/route_constants.dart';
import 'package:riverpod_standard/core/errors/failure_messages.dart';
import 'package:riverpod_standard/core/theme/app_motion.dart';
import 'package:riverpod_standard/core/theme/app_spacing.dart';
import 'package:riverpod_standard/core/utils/utils.dart';
import 'package:riverpod_standard/core/widgets/app_error_view.dart';
import 'package:riverpod_standard/core/widgets/adaptive_scaffold.dart';
import 'package:riverpod_standard/core/widgets/app_loading.dart';
import 'package:riverpod_standard/features/home/domain/entities/product.dart';
import 'package:riverpod_standard/features/home/presentation/providers/home_state_provider.dart';
import 'package:riverpod_standard/features/home/presentation/providers/state/home_state.dart';
import 'package:riverpod_standard/features/home/presentation/widgets/home_drawer.dart';
import 'package:riverpod_standard/shared/providers/app_provider.dart';

@RoutePage()
class HomeScreen extends ConsumerStatefulWidget {
  static const String routeName = RouteConstants.home;
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final scrollController = ScrollController();
  bool isSearchActive = false;
  Timer? _debounce;
  final TextEditingController searchController = TextEditingController();
  @override
  void initState() {
    super.initState();
    scrollController.addListener(scrollControllerListener);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    scrollController.dispose();
    searchController.dispose();
    super.dispose();
  }

  void scrollControllerListener() {
    if (scrollController.position.maxScrollExtent == scrollController.offset) {
      final notifier = ref.read(homeNotifierProvider.notifier);
      if (isSearchActive) {
        notifier.searchProducts(searchController.text);
      } else {
        notifier.fetchProducts();
      }
    }
  }

  void refreshScrollControllerListener() {
    scrollController.removeListener(scrollControllerListener);
    scrollController.addListener(scrollControllerListener);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeNotifierProvider);

    ref.listen(homeNotifierProvider.select((value) => value), ((
      HomeState? previous,
      HomeState next,
    ) {
      if (next.state == HomeConcreteState.endReached) {
        context.showSnackBar(AppStrings.noMoreProductsAvailable);
      } else if (next.state == HomeConcreteState.failure &&
          next.hasData &&
          next.failure != null) {
        // A page failed while the list is on screen: say so instead of
        // failing silently. Scrolling to the end again retries.
        context.showSnackBar(next.failure!.userMessage);
      }
    }));

    return AdaptiveScaffold(
      appBar: AppBar(
        title:
            isSearchActive
                ? TextField(
                  style: Theme.of(context).textTheme.bodyMedium,
                  decoration: InputDecoration(
                    hintText: AppStrings.searchHere,
                    hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    border: UnderlineInputBorder(
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  controller: searchController,
                  onChanged: _onSearchChanged,
                )
                : const Text(AppStrings.home),
        actions: [
          IconButton(
            onPressed: () {
              unawaited(ref.read(microInteractionServiceProvider).buttonTap());
              searchController.clear();
              setState(() {
                isSearchActive = !isSearchActive;
              });
              ref.read(homeNotifierProvider.notifier).resetState();
              if (!isSearchActive) {
                ref.read(homeNotifierProvider.notifier).fetchProducts();
              }
              refreshScrollControllerListener();
            },
            icon: AnimatedScale(
              scale: AppMotion.selectedScale(isSearchActive),
              duration: AppMotion.tabStaggerDuration(0),
              curve: AppMotion.tabScaleCurve,
              child: AnimatedSwitcher(
                duration: AppMotion.tabStaggerDuration(0),
                switchInCurve: AppMotion.tabCurve,
                switchOutCurve: AppMotion.tabCurve,
                child: Icon(
                  isSearchActive ? Icons.clear : Icons.search,
                  key: ValueKey(isSearchActive),
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: const HomeDrawer(),
      maxBodyWidth: AppLayout.contentMaxWidth,
      body:
          state.state == HomeConcreteState.loading ||
                  (state.state == HomeConcreteState.initial && !isSearchActive)
              ? const AppLoading()
              : state.hasData && state.productList.isNotEmpty
              ? Column(
                children: [
                  Expanded(
                    child: Scrollbar(
                      controller: scrollController,
                      child: _ProductList(
                        controller: scrollController,
                        products: state.productList,
                      ),
                    ),
                  ),
                  if (state.state == HomeConcreteState.fetchingMore)
                    const Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.md),
                      child: AppLoading(size: 28),
                    ),
                ],
              )
              : AppErrorView(
                title:
                    state.state == HomeConcreteState.failure
                        ? AppStrings.somethingWentWrong
                        : AppStrings.noProductsFound,
                message:
                    state.failure != null
                        ? state.failure!.userMessage
                        : isSearchActive
                        ? AppStrings.tryDifferentSearchKeyword
                        : AppStrings.refreshListAndTryAgain,
                icon:
                    state.state == HomeConcreteState.failure
                        ? Icons.error_outline
                        : Icons.inventory_2_outlined,
                iconColor:
                    state.state == HomeConcreteState.failure
                        ? null
                        : Theme.of(context).colorScheme.primary,
                retryLabel:
                    state.state == HomeConcreteState.failure
                        ? AppStrings.retry
                        : AppStrings.refresh,
                onRetry: () {
                  unawaited(
                    ref.read(microInteractionServiceProvider).buttonTap(),
                  );
                  ref.read(homeNotifierProvider.notifier).resetState();
                  ref.read(homeNotifierProvider.notifier).fetchProducts();
                },
              ),
    );
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      ref.read(homeNotifierProvider.notifier).searchProducts(query);
    });
  }
}

/// One column on phones (divided list), a card grid on tablets.
class _ProductList extends StatelessWidget {
  const _ProductList({required this.controller, required this.products});

  final ScrollController controller;
  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    if (context.isMobile) {
      return ListView.separated(
        controller: controller,
        itemBuilder: (context, i) => _ProductTile(product: products[i]),
        separatorBuilder: (_, _) => const Divider(),
        itemCount: products.length,
      );
    }
    // Tiles must grow with the user's text size or ListTile overflows.
    final textFactor = (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(
      1.0,
      3.0,
    );
    return LayoutBuilder(
      builder: (context, box) {
        final padding = context.gutter;
        // Column count follows the width actually available (the side panel
        // eats space on tablets), never dropping tiles below a readable width.
        final columns = ((box.maxWidth - padding * 2 + AppSpacing.md) /
                (AppLayout.minTileWidth + AppSpacing.md))
            .floor()
            .clamp(1, 4);
        return GridView.builder(
          controller: controller,
          padding: EdgeInsets.all(padding),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisExtent: AppLayout.tileHeight * textFactor,
            crossAxisSpacing: AppSpacing.md,
            mainAxisSpacing: AppSpacing.md,
          ),
          itemCount: products.length,
          itemBuilder:
              (context, i) => Card(child: _ProductTile(product: products[i])),
        );
      },
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListTile(
      leading: CircleAvatar(
        backgroundImage:
            product.thumbnail.isEmpty ? null : NetworkImage(product.thumbnail),
      ),
      title: Text(product.title, style: text.bodyLarge, maxLines: 1),
      trailing: Text(
        '\$${product.price.toStringAsFixed(2)}',
        style: text.bodyMedium,
      ),
      subtitle: Text(
        product.description,
        style: text.bodyMedium,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
