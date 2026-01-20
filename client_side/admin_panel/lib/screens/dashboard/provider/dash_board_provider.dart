// import 'dart:developer';
// import 'dart:io';

// import 'package:flutter/foundation.dart' hide Category;
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:image_picker/image_picker.dart';

// import '../../../core/data/data_provider.dart';
// import '../../../models/api_response.dart';
// import '../../../models/brand.dart';
// import '../../../models/category.dart';
// import '../../../models/product.dart';
// import '../../../models/sub_category.dart';
// import '../../../models/variant_type.dart';
// import '../../../services/http_services.dart';
// import '../../../utility/snack_bar_helper.dart';

// class DashBoardProvider extends ChangeNotifier {
//   HttpService service = HttpService();
//   final DataProvider _dataProvider;
//   final addProductFormKey = GlobalKey<FormState>();

//   //?text editing controllers in dashBoard screen
//   TextEditingController productNameCtrl = TextEditingController();
//   TextEditingController productDescCtrl = TextEditingController();
//   TextEditingController productQntCtrl = TextEditingController();
//   TextEditingController productPriceCtrl = TextEditingController();
//   TextEditingController productOffPriceCtrl = TextEditingController();

//   //? dropdown value
//   Category? selectedCategory;
//   SubCategory? selectedSubCategory;
//   Brand? selectedBrand;
//   VariantType? selectedVariantType;
//   List<String> selectedVariants = [];

//   Product? productForUpdate;
//   File? selectedMainImage,
//       selectedSecondImage,
//       selectedThirdImage,
//       selectedFourthImage,
//       selectedFifthImage;
//   XFile? imgXFile1, imgXFile2, imgXFile3, imgXFile4, imgXFile5;

//   //? to filter the data depending on the selected dropdown value
//   List<SubCategory> subCategoriesByCategory = [];
//   List<Brand> brandsBySubCategory = [];
//   List<String> variantsByVariantType = [];

//   DashBoardProvider(this._dataProvider);

//   addProduct() async {
//     try {
//       if (selectedMainImage == null) {
//         SnackBarHelper.showErrorSnackBar('Please choose an image!');
//         return; // do not continue
//       }

//       Map<String, dynamic> formDataMap = {
//         'name': productNameCtrl.text,
//         'description': productDescCtrl.text,
//         'proCategoryId': selectedCategory?.sId ?? '',
//         'proSubCategoryId': selectedSubCategory?.sId ?? '',
//         'proBrandId': selectedBrand?.sId ?? '',
//         'price': productPriceCtrl.text,
//         'offerPrice': productOffPriceCtrl.text.isEmpty
//             ? productPriceCtrl.text
//             : productOffPriceCtrl.text,
//         'quantity': productQntCtrl.text,
//         'proVariantTypeId': selectedVariantType?.sId,
//         'proVariantId': selectedVariants,
//       };

//       final FormData form = await createFormDataForMultipleImage(imgXFiles: [
//         {'image1': imgXFile1},
//         {'image2': imgXFile2},
//         {'image3': imgXFile3},
//         {'image4': imgXFile4},
//         {'image5': imgXFile5},
//       ], formData: formDataMap);
//       final response =
//           await service.addItem(endpointUrl: 'products', itemData: form);

//       if (response.isOk) {
//         ApiResponse apiResponse = ApiResponse.fromJson(response.body, null);

//         if (apiResponse.success == true) {
//           clearFields();

//           SnackBarHelper.showSuccessSnackBar(apiResponse.message);
//           log('product added');

//           _dataProvider.getAllProducts();
//         } else {
//           SnackBarHelper.showErrorSnackBar(
//               'Failed to add product: ${apiResponse.message}');
//         }
//       } else {
//         SnackBarHelper.showErrorSnackBar(
//             'Error: ${response.body?['message'] ?? response.statusText}');
//       }
//     } catch (e) {
//       print(e);
//       SnackBarHelper.showErrorSnackBar('An error occurred: $e');
//       rethrow;
//     }
//   }

//   updateProduct() async {
//     try {
//       Map<String, dynamic> formDataMap = {
//         'name': productNameCtrl.text,
//         'description': productDescCtrl.text,
//         'proCategoryId': selectedCategory?.sId ?? '',
//         'proSubCategoryId': selectedSubCategory?.sId ?? '',
//         'proBrandId': selectedBrand?.sId ?? '',
//         'price': productPriceCtrl.text,
//         'offerPrice': productOffPriceCtrl.text.isEmpty
//             ? productPriceCtrl.text
//             : productOffPriceCtrl.text,
//         'quantity': productQntCtrl.text,
//         'proVariantTypeId': selectedVariantType?.sId,
//         'proVariantId': selectedVariants,
//       };

//       final FormData form = await createFormDataForMultipleImage(imgXFiles: [
//         {'image1': imgXFile1},
//         {'image2': imgXFile2},
//         {'image3': imgXFile3},
//         {'image4': imgXFile4},
//         {'image5': imgXFile5},
//       ], formData: formDataMap);
//       final response = await service.updateItem(
//           endpointUrl: 'products',
//           itemId: '${productForUpdate?.sId}',
//           itemData: form);

//       if (response.isOk) {
//         ApiResponse apiResponse = ApiResponse.fromJson(response.body, null);

//         if (apiResponse.success == true) {
//           clearFields();

//           SnackBarHelper.showSuccessSnackBar(apiResponse.message);
//           log('product updated');

//           _dataProvider.getAllProducts();
//         } else {
//           SnackBarHelper.showErrorSnackBar(
//               'Failed to update product: ${apiResponse.message}');
//         }
//       } else {
//         SnackBarHelper.showErrorSnackBar(
//             'Error: ${response.body?['message'] ?? response.statusText}');
//       }
//     } catch (e) {
//       print(e);
//       SnackBarHelper.showErrorSnackBar('An error occurred: $e');
//       rethrow;
//     }
//   }

//   submitProduct() => productForUpdate != null ? updateProduct() : addProduct();

//   deleteProduct(Product product) async {
//     try {
//       Response response = await service.deleteItem(
//           endpointUrl: 'products', itemId: product.sId ?? '');

//       if (response.isOk) {
//         ApiResponse apiResponse = ApiResponse.fromJson(response.body, null);

//         if (apiResponse.success == true) {
//           SnackBarHelper.showSuccessSnackBar('Product deleted successfully!');
//           _dataProvider.getAllProducts();
//         }
//       } else {
//         SnackBarHelper.showErrorSnackBar(
//             'Error: ${response.body?['message'] ?? response.statusText}');
//       }
//     } catch (e) {
//       print(e);
//       rethrow;
//     }
//   }

//   void pickImage({required int imageCardNumber}) async {
//     final ImagePicker picker = ImagePicker();
//     final XFile? image = await picker.pickImage(source: ImageSource.gallery);
//     if (image != null) {
//       if (imageCardNumber == 1) {
//         selectedMainImage = File(image.path);
//         imgXFile1 = image;
//       } else if (imageCardNumber == 2) {
//         selectedSecondImage = File(image.path);
//         imgXFile2 = image;
//       } else if (imageCardNumber == 3) {
//         selectedThirdImage = File(image.path);
//         imgXFile3 = image;
//       } else if (imageCardNumber == 4) {
//         selectedFourthImage = File(image.path);
//         imgXFile4 = image;
//       } else if (imageCardNumber == 5) {
//         selectedFifthImage = File(image.path);
//         imgXFile5 = image;
//       }
//       notifyListeners();
//     }
//   }

//   Future<FormData> createFormDataForMultipleImage({
//     required List<Map<String, XFile?>>? imgXFiles,
//     required Map<String, dynamic> formData,
//   }) async {
//     // Loop over the provided image files and add them to the form data
//     if (imgXFiles != null) {
//       for (int i = 0; i < imgXFiles.length; i++) {
//         XFile? imgXFile = imgXFiles[i]['image' + (i + 1).toString()];
//         if (imgXFile != null) {
//           // Check if it's running on the web
//           if (kIsWeb) {
//             String fileName = imgXFile.name;
//             Uint8List byteImg = await imgXFile.readAsBytes();
//             formData['image' + (i + 1).toString()] =
//                 MultipartFile(byteImg, filename: fileName);
//           } else {
//             String filePath = imgXFile.path;
//             String fileName = filePath.split('/').last;
//             formData['image' + (i + 1).toString()] =
//                 await MultipartFile(filePath, filename: fileName);
//           }
//         }
//       }
//     }

//     // Create and return the FormData object
//     final FormData form = FormData(formData);
//     return form;
//   }

//   filterSubcategory(Category category) {
//     selectedSubCategory = null;
//     selectedBrand = null;
//     selectedCategory = category;
//     subCategoriesByCategory.clear();

//     subCategoriesByCategory = _dataProvider.subCategories
//         .where((subCategory) => subCategory.categoryId?.sId == category.sId)
//         .toList();
//     notifyListeners();
//   }

//   filterBrand(SubCategory subCategory) {
//     selectedBrand = null;
//     selectedSubCategory = subCategory;
//     brandsBySubCategory.clear();

//     brandsBySubCategory = _dataProvider.brands
//         .where((brand) => brand.subCategoryId?.sId == subCategory.sId)
//         .toList();
//     notifyListeners();
//   }

//   filterVariant(VariantType variantType) {
//     selectedVariants = [];
//     selectedVariantType = variantType;

//     variantsByVariantType = _dataProvider.variants
//         .where((variant) => variant.variantTypeId?.sId == variantType.sId)
//         .toList()
//         .map((variant) => variant.name ?? '')
//         .toList();
//     notifyListeners();
//   }

//   setDataForUpdateProduct(Product? product) {
//     if (product != null) {
//       productForUpdate = product;

//       productNameCtrl.text = product.name ?? '';
//       productDescCtrl.text = product.description ?? '';
//       productPriceCtrl.text = product.price.toString();
//       productOffPriceCtrl.text = '${product.offerPrice}';
//       productQntCtrl.text = '${product.quantity}';

//       selectedCategory = _dataProvider.categories.firstWhereOrNull(
//           (element) => element.sId == product.proCategoryId?.sId);

//       final newListCategory = _dataProvider.subCategories
//           .where((subcategory) =>
//               subcategory.categoryId?.sId == product.proCategoryId?.sId)
//           .toList();

//       subCategoriesByCategory = newListCategory;
//       selectedSubCategory = _dataProvider.subCategories.firstWhereOrNull(
//           (element) => element.sId == product.proSubCategoryId?.sId);

//       final newListBrand = _dataProvider.brands
//           .where((brand) =>
//               brand.subCategoryId?.sId == product.proSubCategoryId?.sId)
//           .toList();

//       brandsBySubCategory = newListBrand;
//       selectedBrand = _dataProvider.brands.firstWhereOrNull(
//           (element) => element.sId == product.proBrandId?.sId);

//       selectedVariantType = _dataProvider.variantTypes.firstWhereOrNull(
//           (element) => element.sId == product.proVariantTypeId?.sId);

//       final newListVariant = _dataProvider.variants
//           .where((variant) =>
//               variant.variantTypeId?.sId == product.proVariantTypeId?.sId)
//           .toList();

//       final List<String> variantNames =
//           newListVariant.map((variant) => variant.name ?? '').toList();

//       variantsByVariantType = variantNames;
//       selectedVariants = product.proVariantId ?? [];
//     } else {
//       clearFields();
//     }
//   }

//   clearFields() {
//     productNameCtrl.clear();
//     productDescCtrl.clear();
//     productPriceCtrl.clear();
//     productOffPriceCtrl.clear();
//     productQntCtrl.clear();

//     selectedMainImage = null;
//     selectedSecondImage = null;
//     selectedThirdImage = null;
//     selectedFourthImage = null;
//     selectedFifthImage = null;

//     imgXFile1 = null;
//     imgXFile2 = null;
//     imgXFile3 = null;
//     imgXFile4 = null;
//     imgXFile5 = null;

//     selectedCategory = null;
//     selectedSubCategory = null;
//     selectedBrand = null;
//     selectedVariantType = null;
//     selectedVariants = [];

//     productForUpdate = null;

//     subCategoriesByCategory = [];
//     brandsBySubCategory = [];
//     variantsByVariantType = [];
//   }

//   updateUI() {
//     notifyListeners();
//   }
// }
// dash_board_provider.dart
import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io' show File;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

// conditional import helper: uses web_image_picker.dart on web, web_stub.dart otherwise
import 'web_image_picker.dart'if (dart.library.html) 'web_image_picker.dart';

import '../../../core/data/data_provider.dart';
import '../../../models/api_response.dart';
import '../../../models/brand.dart';
import '../../../models/category.dart';
import '../../../models/product.dart';
import '../../../models/sub_category.dart';
import '../../../models/variant_type.dart';
import '../../../services/http_services.dart';

class DashBoardProvider extends ChangeNotifier {
  // ⚠️ عدّل هذا حسب عنوان السيرفر/المنفذ لديك:
  // مثال على جهاز التطوير: http://192.168.1.10:5000 أو http://localhost:5000 (ولكن لا تستخدم localhost للويب)
  String baseUrl = "http://localhost:5000";

  // حالة الـ form وحقول
  TextEditingController nameController = TextEditingController();
  TextEditingController priceController = TextEditingController();
  TextEditingController quantityController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();

  // صور للـ mobile (File) أو للـ web (bytes)
  File? pickedImageMobile;
  Uint8List? pickedImageWebBytes;
  String? pickedImageWebName;

  // image picker instance
  final ImagePicker _picker = ImagePicker();

  // بيانات مساعدة (قوائم/categories/brands...)
  List<Category> categories = [];
  List<SubCategory> subCategoriesByCategory = [];
  List<Brand> brandsBySubCategory = [];
  List<VariantType> variantsByVariantType = [];

  // حالات اختيار
  Category? selectedCategory;
  SubCategory? selectedSubCategory;
  Brand? selectedBrand;
  VariantType? selectedVariantType;
  List<String> selectedVariants = [];

  // تحميل/ارسال
  bool isUploading = false;

  DashBoardProvider() {
    // إذا تريد جلب baseUrl من DataProvider أو ملف إعدادات اخر:
    try {
      // مثال: إذا عندك DataProvider يعطينا baseUrl
      // baseUrl = DataProvider().baseUrl ?? baseUrl;
    } catch (e) {
      // ignore
    }
  }

  // -------------------------
  // اختيار صورة (Mobile)
  // -------------------------
  Future<void> pickImageMobile() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      pickedImageMobile = File(picked.path);
      pickedImageWebBytes = null;
      pickedImageWebName = null;
      notifyListeners();
    }
  }

  // -------------------------
  // اختيار صورة (Web)
  // -------------------------
  // يستخدم ملف المساعد web_image_picker.dart عند بناء Web
  Future<void> pickImageWeb() async {
    if (!kIsWeb) return;
    try {
      final webFile = await pickWebImage(); // من web_image_picker.dart (conditional)
      if (webFile != null) {
        pickedImageWebBytes = webFile.bytes;
        pickedImageWebName = webFile.name;
        pickedImageMobile = null;
        notifyListeners();
      }
    } catch (e, st) {
      log("pickImageWeb error: $e\n$st");
    }
  }

  // -------------------------
  // تنظيف الحقول
  // -------------------------
  void clearForm() {
    nameController.clear();
    priceController.clear();
    quantityController.clear();
    descriptionController.clear();
    pickedImageMobile = null;
    pickedImageWebBytes = null;
    pickedImageWebName = null;
    selectedCategory = null;
    selectedSubCategory = null;
    selectedBrand = null;
    selectedVariantType = null;
    selectedVariants = [];
    notifyListeners();
  }

  // -------------------------
  // إرسال منتج (Web + Mobile)
  // -------------------------
  Future<ApiResponse> uploadProduct() async {
    isUploading = true;
    notifyListeners();

    try {
      final uri = Uri.parse("$baseUrl/products"); // تأكد من المسار حسب server (قد يكون /products أو /api/products)
      final request = http.MultipartRequest('POST', uri);

      // حقول نصية
      request.fields['name'] = nameController.text;
      request.fields['price'] = priceController.text;
      request.fields['quantity'] = quantityController.text;
      request.fields['description'] = descriptionController.text;

      // إذا تستخدم IDs للفئات:
      if (selectedCategory != null) {
        request.fields['proCategoryId'] = selectedCategory!.id ?? selectedCategory!.sId ?? selectedCategory!.toString();
      }
      if (selectedSubCategory != null) {
        request.fields['proSubCategoryId'] = selectedSubCategory!.id ?? selectedSubCategory!.sId ?? selectedSubCategory!.toString();
      }
      if (selectedBrand != null) {
        request.fields['proBrandId'] = selectedBrand!.id ?? selectedBrand!.sId ?? selectedBrand!.toString();
      }

      // إضافة الصورة الأولى (تأكد أن السيرفر ينتظر image1..image5)
      if (kIsWeb) {
        if (pickedImageWebBytes != null && pickedImageWebName != null) {
          final multipartFile = http.MultipartFile.fromBytes(
            'image1',
            pickedImageWebBytes!,
            filename: pickedImageWebName!,
          );
          request.files.add(multipartFile);
        }
      } else {
        if (pickedImageMobile != null) {
          final stream = http.ByteStream(pickedImageMobile!.openRead());
          final length = await pickedImageMobile!.length();
          final multipartFile = http.MultipartFile(
            'image1',
            stream,
            length,
            filename: pickedImageMobile!.path.split('/').last,
          );
          request.files.add(multipartFile);
        }
      }

      // إذا كان السيرفر يتطلب توكن:
      // request.headers['Authorization'] = 'Bearer $yourToken';

      final streamedResponse = await request.send();
      final resp = await http.Response.fromStream(streamedResponse);
      isUploading = false;
      notifyListeners();

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        // نقرأ الرد المتوقع: { success: true, data: {...} }
        final body = resp.body;
        log("uploadProduct response: $body");
        return ApiResponse(success: true, message: "Product uploaded");
      } else {
        log("uploadProduct failed ${resp.statusCode}: ${resp.body}");
        return ApiResponse(success: false, message: "Upload failed: ${resp.statusCode}");
      }
    } catch (e, st) {
      isUploading = false;
      notifyListeners();
      log("uploadProduct exception: $e\n$st");
      return ApiResponse(success: false, message: e.toString());
    }
  }

  // -------------------------
  // مثال: جلب كل المنتجات (GET)
  // -------------------------
  Future<List<Product>> fetchProducts() async {
    try {
      final url = Uri.parse("$baseUrl/products");
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final decoded = httpServicesParseResponse(res); // إذا لديك دالة للـ parsing في project; إن لم توجد، حلّل JSON يدوياً
        // توقع أن السيرفر يرجع { success: true, data: [ ... ] }
        final data = decoded['data'] as List<dynamic>;
        final products = data.map((e) => Product.fromJson(e)).toList();
        return products;
      } else {
        log("fetchProducts status ${res.statusCode} ${res.body}");
        return [];
      }
    } catch (e, st) {
      log("fetchProducts error $e\n$st");
      return [];
    }
  }

  // مساعدة بسيطة لعمل notify
  void updateUI() {
    notifyListeners();
  }
}

// -----------------------------
// Helper: تُستخدم داخل هذا الملف للتعامل مع استجابة السيرفر (يمكن تعديلها حسب تنسيق المشروع)
// -----------------------------
dynamic httpServicesParseResponse(http.Response res) {
  try {
    return res.body.isNotEmpty ? jsonDecode(res.body) : {};
  } catch (e) {
    log("parse response error: $e");
    return {};
  }
}
