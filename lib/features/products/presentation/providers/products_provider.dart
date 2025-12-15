import 'package:flutter_riverpod/legacy.dart';

import '../../domain/domain.dart';
import 'products_repository_provider.dart';

// State Notifier Provider

// STATE:
class ProductsState {
  final bool isLoading;
  final bool isLastPage;
  final int limit;
  final int offset;
  final List<Product> products;

  ProductsState({
    this.isLoading = false,
    this.isLastPage = false,
    this.limit = 10,
    this.offset = 0,
    this.products = const [],
  });

  ProductsState copyWith({
    bool? isLoading,
    bool? isLastPage,
    int? limit,
    int? offset,
    List<Product>? products,
  }) {
    return ProductsState(
      isLoading: isLoading ?? this.isLoading,
      isLastPage: isLastPage ?? this.isLastPage,
      limit: limit ?? this.limit,
      offset: offset ?? this.offset,
      products: products ?? this.products,
    );
  }
}

// NOTIFIER:

class ProductsNotifier extends StateNotifier<ProductsState> {
  final ProductsRepository productsRepository;

  ProductsNotifier({required this.productsRepository})
      : super(ProductsState()) {
    loadNextPage();
  }

  Future loadNextPage() async {
    if (state.isLoading || state.isLastPage) return;

    state = state.copyWith(isLoading: true);

    final products = await productsRepository.getProductsByPage(
        limit: state.limit, offset: state.offset);

    if (products.isEmpty) {
      state = state.copyWith(isLoading: false, isLastPage: true);
      return;
    }
    state = state.copyWith(
      isLoading: false,
      isLastPage: false,
      offset: state.offset + state.limit,
      products: [...state.products, ...products],
    );
  }

  Future<bool> createOrUpdateProduct(Map<String, dynamic> productLike) async {
    try {
      final product =
          await productsRepository.createOrUpdateProduct(productLike);
      final isProductInState = state.products.any((p) => p.id == product.id);
      if (isProductInState) {
        state = state.copyWith(
          products: state.products
              .map((p) => p.id == product.id ? product : p)
              .toList(),
        );
      } else {
        state = state.copyWith(
          products: [...state.products, product],
        );
      }
      return true;
    } catch (e) {
      return false;
    }
  }
}

// PROVIDER:
final productsProvider =
    StateNotifierProvider<ProductsNotifier, ProductsState>((ref) {
  final productsRepository = ref.watch(productsRepositoryProvider);
  return ProductsNotifier(productsRepository: productsRepository);
});
