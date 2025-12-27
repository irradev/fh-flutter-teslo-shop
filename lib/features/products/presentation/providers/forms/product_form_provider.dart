import 'package:flutter_riverpod/legacy.dart';
import 'package:formz/formz.dart';

import '../../../../../config/constants/environment.dart';
import '../../../../shared/shared.dart';
import '../../../domain/domain.dart';
import '../providers.dart';

enum FormzInputs { title, slug, price, inStock }

enum FormzStatus { initial, loading, success, error }

class ProductFormState {
  final bool isFormValid;
  final String? id;
  final Title title;
  final Slug slug;
  final Price price;
  final Stock inStock;
  final List<String> sizes;
  final String gender;
  final String description;
  final String tags;
  final List<String> images;
  final FormzStatus formStatus;

  ProductFormState({
    this.isFormValid = false,
    this.id,
    this.title = const Title.dirty(''),
    this.slug = const Slug.dirty(''),
    this.price = const Price.dirty(0),
    this.inStock = const Stock.dirty(0),
    this.sizes = const [],
    this.gender = 'men',
    this.description = '',
    this.tags = '',
    this.images = const [],
    this.formStatus = FormzStatus.initial,
  });

  ProductFormState copyWith({
    bool? isFormValid,
    String? id,
    Title? title,
    Slug? slug,
    Price? price,
    Stock? inStock,
    List<String>? sizes,
    String? gender,
    String? description,
    String? tags,
    List<String>? images,
    FormzStatus? formStatus,
  }) {
    return ProductFormState(
      isFormValid: isFormValid ?? this.isFormValid,
      id: id ?? this.id,
      title: title ?? this.title,
      slug: slug ?? this.slug,
      price: price ?? this.price,
      inStock: inStock ?? this.inStock,
      sizes: sizes ?? this.sizes,
      gender: gender ?? this.gender,
      description: description ?? this.description,
      tags: tags ?? this.tags,
      images: images ?? this.images,
      formStatus: formStatus ?? this.formStatus,
    );
  }
}

class ProductFormNotifier extends StateNotifier<ProductFormState> {
  final Future<bool> Function(Map<String, dynamic> productLike)?
      onSubmitCallback;

  ProductFormNotifier({this.onSubmitCallback, required Product product})
      : super(ProductFormState(
          formStatus: FormzStatus.initial,
          id: product.id,
          title: Title.dirty(product.title),
          slug: Slug.dirty(product.slug),
          price: Price.dirty(product.price),
          inStock: Stock.dirty(product.stock),
          sizes: product.sizes,
          gender: product.gender,
          description: product.description,
          tags: product.tags.join(', '),
          images: product.images,
        ));

  Future<bool> onFormSubmit() async {
    _touchedEverything();
    if (!state.isFormValid) return false;
    if (onSubmitCallback == null) return false;

    final productLike = {
      'id': state.id == 'new' ? null : state.id,
      'title': state.title.value,
      'slug': state.slug.value,
      'price': state.price.value,
      'stock': state.inStock.value,
      'sizes': state.sizes,
      'gender': state.gender,
      'description': state.description,
      'tags': state.tags.split(',').map((e) => e.trim()).toList(),
      'images': state.images.map((image) {
        return image.replaceAll('${Environment.apiUrl}/files/product/', '');
      }).toList(),
    };

    state = state.copyWith(formStatus: FormzStatus.loading);

    try {
      final result = await onSubmitCallback!(productLike);
      state = state.copyWith(
          formStatus: result ? FormzStatus.success : FormzStatus.error);
      return result;
    } catch (e) {
      state = state.copyWith(formStatus: FormzStatus.error);
      return false;
    }
  }

  void _touchedEverything() {
    state = state.copyWith(
      isFormValid: formzValidate(),
      formStatus: FormzStatus.initial,
    );
  }

  void updateProductImage(String image) {
    state = state.copyWith(
      images: [...state.images, image],
    );
  }

  void onTitleChanged(String value) {
    state = state.copyWith(
      title: Title.dirty(value),
      isFormValid: formzValidate(input: FormzInputs.title, value: value),
    );
  }

  void onSlugChanged(String value) {
    state = state.copyWith(
      slug: Slug.dirty(value),
      isFormValid: formzValidate(input: FormzInputs.slug, value: value),
    );
  }

  void onPriceChanged(String value) {
    final price = double.tryParse(value) ?? -1;
    state = state.copyWith(
      price: Price.dirty(price),
      isFormValid: formzValidate(input: FormzInputs.price, value: price),
    );
  }

  void onStockChanged(String value) {
    final stock = int.tryParse(value) ?? -1;
    state = state.copyWith(
      inStock: Stock.dirty(stock),
      isFormValid: formzValidate(input: FormzInputs.inStock, value: stock),
    );
  }

  void onSizesChanged(List<String> value) {
    state = state.copyWith(
      sizes: value,
    );
  }

  void onGenderChanged(String value) {
    state = state.copyWith(
      gender: value,
    );
  }

  void onDescriptionChanged(String value) {
    state = state.copyWith(
      description: value,
    );
  }

  void onTagsChanged(String value) {
    state = state.copyWith(
      tags: value,
    );
  }

  void onImagesChanged(List<String> value) {
    state = state.copyWith(
      images: value,
    );
  }

  bool formzValidate<T>({FormzInputs? input, T? value}) {
    return Formz.validate([
      Title.dirty(input == FormzInputs.title
          ? value == null
              ? state.title.value
              : value as String
          : state.title.value),
      Slug.dirty(input == FormzInputs.slug
          ? value == null
              ? state.slug.value
              : value as String
          : state.slug.value),
      Price.dirty(input == FormzInputs.price
          ? value == null
              ? state.price.value
              : value as double
          : state.price.value),
      Stock.dirty(input == FormzInputs.inStock
          ? value == null
              ? state.inStock.value
              : value as int
          : state.inStock.value),
    ]);
  }
}

final productFormProvider = StateNotifierProvider.autoDispose
    .family<ProductFormNotifier, ProductFormState, Product>(
  (ref, product) {
    final createOrUpdateProductCallback =
        ref.watch(productsProvider.notifier).createOrUpdateProduct;
    return ProductFormNotifier(
        product: product, onSubmitCallback: createOrUpdateProductCallback);
  },
);
