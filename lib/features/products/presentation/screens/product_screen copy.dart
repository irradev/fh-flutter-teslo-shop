import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/product_provider.dart';

class ProductScreen extends ConsumerStatefulWidget {
  final String productId;

  const ProductScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends ConsumerState<ProductScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(productProvider(widget.productId).notifier).loadProduct();
  }

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productProvider(widget.productId));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product'),
      ),
      body: productState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: Text('Product: ${productState.product?.title}'),
            ),
    );
  }
}
