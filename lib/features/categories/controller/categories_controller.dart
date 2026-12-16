import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/models/categories_response_model.dart';
import 'package:e_commerce_app/core/repositories/product_repository.dart';
import 'package:e_commerce_app/core/services/api_service.dart';
import 'package:e_commerce_app/core/services/atelier_store_service.dart';
import 'package:e_commerce_app/core/utils/helpers/atelier_feedback.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Manages Categories taxonomy fetched from `GET /categories`, filtering, and 4-state UI.
class CategoriesController extends GetxController {
  CategoriesController(this._productRepository);

  final ProductRepository _productRepository;
  final AtelierStoreService _store = AtelierStoreService.to;
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  int get cartBadgeCount => _store.cartTotalQuantity;

  final Rx<ViewState> viewState = ViewState.loading.obs;
  final RxString selectedDiscipline = 'ALL DISCIPLINES'.obs;
  final RxString searchQuery = ''.obs;
  final RxList<CategoryDepartment> allDepartments = <CategoryDepartment>[].obs;
  final Rxn<CategoriesResponseModel> categorySummary =
      Rxn<CategoriesResponseModel>();
  final RxString errorMessage =
      'Could not retrieve department taxonomy. Please try again.'.obs;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(_onSearchChanged);
    loadCategories();
  }

  void _onSearchChanged() {
    searchQuery.value = searchController.text.trim();
  }

  Future<void> loadCategories() async {
    viewState.value = ViewState.loading;

    try {
      final response = await _productRepository.getCategories();
      categorySummary.value = response;
      allDepartments.assignAll(_mapApiCategoriesToDepartments(response));
      viewState.value = allDepartments.isEmpty
          ? ViewState.empty
          : ViewState.data;
    } on ApiException catch (error) {
      errorMessage.value = error.message;
      viewState.value = ViewState.error;
    } catch (_) {
      errorMessage.value =
          'Could not retrieve department taxonomy. Please try again.';
      viewState.value = ViewState.error;
    }
  }

  List<CategoryDepartment> _mapApiCategoriesToDepartments(
    CategoriesResponseModel response,
  ) {
    final genders = response.genderCategories
        .map((e) => e.toLowerCase())
        .toSet();
    final types = response.productTypes.map((e) => e.toLowerCase()).toSet();

    if (genders.isEmpty && types.isEmpty) {
      return const <CategoryDepartment>[];
    }

    final totalLabel = response.totalProducts > 0
        ? '${response.totalProducts} CATALOG ITEMS'
        : 'EXPLORE CURATED EDIT';

    final list = <CategoryDepartment>[];
    if (genders.contains('women')) {
      list.add(
        CategoryDepartment(
          editionCode: '01 · GENDER',
          title: 'Women',
          itemCountLabel: totalLabel,
          disciplineGroup: 'APPAREL',
          searchKeyword: '',
          genderFilter: 'women',
          imageAsset: 'assets/images/onboarding_3.jpg',
        ),
      );
    }
    if (genders.contains('men')) {
      list.add(
        CategoryDepartment(
          editionCode: '02 · GENDER',
          title: 'Men',
          itemCountLabel: totalLabel,
          disciplineGroup: 'APPAREL',
          searchKeyword: '',
          genderFilter: 'men',
          imageAsset: 'assets/images/splash.jpg',
        ),
      );
    }
    if (types.contains('accessories') || types.contains('bags')) {
      list.add(
        const CategoryDepartment(
          editionCode: '03 · CATEGORY',
          title: 'Bags & Leather',
          itemCountLabel: 'ACCESSORIES & CARRY',
          disciplineGroup: 'LEATHERGOODS',
          searchKeyword: '',
          typeFilter: 'accessories',
          imageAsset: 'assets/images/onboarding_1.jpg',
        ),
      );
    }
    if (types.contains('footwear')) {
      list.add(
        const CategoryDepartment(
          editionCode: '04 · CATEGORY',
          title: 'Shoes & Boots',
          itemCountLabel: 'FOOTWEAR COLLECTION',
          disciplineGroup: 'LEATHERGOODS',
          searchKeyword: '',
          typeFilter: 'footwear',
          imageAsset: 'assets/images/onboarding_2.jpg',
        ),
      );
    }
    if (types.contains('dress') ||
        types.contains('shirt') ||
        types.contains('pant')) {
      final preferredType = types.contains('dress')
          ? 'dress'
          : (types.contains('shirt') ? 'shirt' : 'pant');
      list.add(
        CategoryDepartment(
          editionCode: '05 · APPAREL',
          title: 'Accessories',
          itemCountLabel: 'READY-TO-WEAR & EDITS',
          disciplineGroup: 'LEATHERGOODS',
          searchKeyword: '',
          typeFilter: preferredType,
          imageAsset: 'assets/images/onboarding_1.jpg',
        ),
      );
    }
    if (genders.contains('kids')) {
      list.add(
        const CategoryDepartment(
          editionCode: '06 · GENDER',
          title: 'Kids & Mini',
          itemCountLabel: 'KIDS CAPSULE',
          disciplineGroup: 'APPAREL',
          searchKeyword: '',
          genderFilter: 'kids',
          imageAsset: 'assets/images/onboarding_2.jpg',
        ),
      );
    }

    return list;
  }

  void retryLoad() {
    loadCategories();
  }

  void selectDiscipline(String discipline) {
    selectedDiscipline.value = discipline;
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  void resetFilters() {
    selectedDiscipline.value = 'ALL DISCIPLINES';
    clearSearch();
  }

  List<CategoryDepartment> get filteredDepartments {
    final discipline = selectedDiscipline.value;
    final query = searchQuery.value.toLowerCase();

    return allDepartments.where((dept) {
      final matchesDiscipline =
          discipline == 'ALL DISCIPLINES' || dept.disciplineGroup == discipline;
      final matchesQuery =
          query.isEmpty ||
          dept.title.toLowerCase().contains(query) ||
          dept.disciplineGroup.toLowerCase().contains(query);
      return matchesDiscipline && matchesQuery;
    }).toList();
  }

  void openDepartment(CategoryDepartment department) {
    Get.toNamed<void>(
      AppRoutes.search,
      arguments: <String, String?>{
        'gender': department.genderFilter,
        'type': department.typeFilter,
        'search': department.searchKeyword,
      },
    );
  }

  void requestConsultation() {
    AtelierFeedback.showInfo(
      'Bespoke Concierge',
      'Consultation request preview sent to our Paris & Milan stylists.',
    );
  }

  @override
  void onClose() {
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    searchFocusNode.dispose();
    super.onClose();
  }
}
