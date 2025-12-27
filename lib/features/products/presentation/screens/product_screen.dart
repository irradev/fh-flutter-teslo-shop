import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/shared.dart';
import '../providers/providers.dart';
import '../views/product_view.dart';

class ProductScreen extends ConsumerStatefulWidget {
  final String productId;
  const ProductScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends ConsumerState<ProductScreen> {
  void showSnackbar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productProvider(widget.productId));

    if (productState.isLoading) return const FullScreenLoader();
    final productFormState =
        ref.watch(productFormProvider(productState.product!));

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(productState.product!.id == 'new'
              ? 'Nuevo Producto'
              : 'Editar Producto'),
          actions: [
            // IconButton(
            //   onPressed: () {
            //     ref.read(productProvider(productId).notifier).loadProduct();
            //   },
            //   icon: const Icon(Icons.refresh),
            // )
            IconButton(
              onPressed: () async {
                final photoPath =
                    await CameraGalleryServiceImpl().selectPhoto();
                if (photoPath == null) return;
                ref
                    .read(productFormProvider(productState.product!).notifier)
                    .updateProductImage(photoPath);
              },
              icon: const Icon(Icons.photo_library_outlined),
            ),
            IconButton(
              onPressed: () async {
                final photoPath = await CameraGalleryServiceImpl().takePhoto();
                if (photoPath == null) return;
                ref
                    .read(productFormProvider(productState.product!).notifier)
                    .updateProductImage(photoPath);
              },
              icon: const Icon(Icons.camera_alt_outlined),
            )
          ],
        ),
        body: ProductView(product: productState.product!),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            FocusScope.of(context).unfocus();
            if (productState.product == null) return;
            if (productFormState.formStatus == FormzStatus.loading) return;
            final result = await ref
                .read(productFormProvider(productState.product!).notifier)
                .onFormSubmit();

            if (!mounted) return;

            if (result) {
              showSnackbar('Producto guardado correctamente');
            } else {
              showSnackbar('Error al guardar el producto');
            }
          },
          child: Icon(productFormState.formStatus == FormzStatus.loading
              ? Icons.hourglass_empty
              : Icons.save_as_outlined),
        ),
      ),
    );
  }
}
