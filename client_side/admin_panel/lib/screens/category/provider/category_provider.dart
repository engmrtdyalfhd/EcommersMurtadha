import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';

import 'package:admin/models/api_response.dart';
import 'package:admin/utility/snack_bar_helper.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart' as dio;

import '../../../core/data/data_provider.dart';
import '../../../models/category.dart';
import '../../../services/http_services.dart';

class CategoryProvider extends ChangeNotifier {
  HttpService service = HttpService();
  final DataProvider _dataProvider;
  final addCategoryFormKey = GlobalKey<FormState>();
  TextEditingController categoryNameCtrl = TextEditingController();
  Category? categoryForUpdate;

  File? selectedImage;
  XFile? imgXFile;

  CategoryProvider(this._dataProvider);

  addCategory() async {
    try {
      if (selectedImage == null) {
        SnackBarHelper.showErrorSnackBar('Please choose an image!');
        return; // do not continue
      }

      Map<String, dynamic> formDataMap = {
        'name': categoryNameCtrl.text,
        'image': 'no_data', //? image path will be added from server side
      };

      final dio.FormData form =
          await createFormData(imgXFile: imgXFile, formData: formDataMap);
      final response =
          await service.addItem(endpointUrl: 'categories', itemData: form);

      if (response.isOk) {
        ApiResponse apiResponse = ApiResponse.fromJson(response.body, null);

        if (apiResponse.success == true) {
          clearFields();

          SnackBarHelper.showSuccessSnackBar(apiResponse.message);
          log('category added');

          _dataProvider.getAllCategories();
        } else {
          SnackBarHelper.showErrorSnackBar(
              'Failed to add category: ${apiResponse.message}');
        }
      } else {
        SnackBarHelper.showErrorSnackBar(
            'Error: ${response.body?['message'] ?? response.statusText}');
      }
    } catch (e) {
      print(e);
      SnackBarHelper.showErrorSnackBar('An error occurred: $e');
      rethrow;
    }
  }

  updateCategory() async {
    try {
      print("'name': categoryNameCtrl.text=${categoryNameCtrl.text}");
      Map<String, dynamic> formDataMap = {
        'name': categoryNameCtrl.text,
        'image': categoryForUpdate?.image ?? '',
      };

      final dio.FormData form =
          await createFormData(imgXFile: imgXFile, formData: formDataMap);
      final response = await service.updateItem(
          endpointUrl: 'categories',
          itemId: categoryForUpdate?.sId ?? '',
          itemData: form);

      if (response.isOk) {
        ApiResponse apiResponse = ApiResponse.fromJson(response.body, null);

        if (apiResponse.success == true) {
          clearFields();

          SnackBarHelper.showSuccessSnackBar(apiResponse.message);
          log('category updated');

          _dataProvider.getAllCategories();
        } else {
          SnackBarHelper.showErrorSnackBar(
              'Failed to update category: ${apiResponse.message}');
        }
      } else {
        SnackBarHelper.showErrorSnackBar(
            'Error: ${response.body?['message'] ?? response.statusText}');
      }
    } catch (e) {
      print(e);
      SnackBarHelper.showErrorSnackBar('An error occurred: $e');
      rethrow;
    }
  }

  submitCategory() async =>
      categoryForUpdate != null ? updateCategory() : addCategory();

  deleteCategory(Category category) async {
    try {
      Response response = await service.deleteItem(
          endpointUrl: 'categories', itemId: category.sId ?? '');

      if (response.isOk) {
        ApiResponse apiResponse = ApiResponse.fromJson(response.body, null);

        if (apiResponse.success == true) {
          SnackBarHelper.showSuccessSnackBar('Category deleted successfully!');
          _dataProvider.getAllCategories();
        }
      } else {
        SnackBarHelper.showErrorSnackBar(
            'Error: ${response.body?['message'] ?? response.statusText}');
      }
    } catch (e) {
      print(e);
      rethrow;
    }
  }

  void pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      selectedImage = File(image.path);
      imgXFile = image;
      notifyListeners();
    }
  }

  // //? to create form data for sending image with body
  // Future<dio.FormData> createFormData(
  //     {XFile? imgXFile, required Map<String, dynamic> formData}) async {
  //   if (imgXFile != null) {
  //     dio.MultipartFile multipartFile;
  //     final String fileName = imgXFile.name;
  //     if (kIsWeb) {
  //       final Uint8List byteImg = await imgXFile.readAsBytes();
  //       multipartFile =
  //           dio.MultipartFile.fromBytes(byteImg, filename: fileName);
  //     } else {
  //       multipartFile =
  //           await dio.MultipartFile.fromFile(imgXFile.path, filename: fileName);
  //     }
  //     formData['img'] = multipartFile;
  //   }
  //   final dio.FormData form = dio.FormData.fromMap(formData);
  //   return form;
  // }

  Future<dio.FormData> createFormData(
      {XFile? imgXFile, required Map<String, dynamic> formData}) async {
    if (imgXFile != null) {
      dio.MultipartFile? multipartFile;
      final String fileName = imgXFile.name;
      if (kIsWeb) {
        final Uint8List bytes = await imgXFile.readAsBytes();
        multipartFile = dio.MultipartFile.fromBytes(bytes, filename: fileName);
      } else {
        multipartFile =
            await dio.MultipartFile.fromFile(imgXFile.path, filename: fileName);
      }
      formData['img'] = multipartFile;
    }
    // final dio.FormData form = dio.FormData.fromMap(formData);
    return dio.FormData.fromMap(formData);
  }

  //? set data for update on editing
  setDataForUpdateCategory(Category? category) {
    if (category != null) {
      clearFields();
      categoryForUpdate = category;
      categoryNameCtrl.text = category.name ?? '';
    } else {
      clearFields();
    }
  }

  //? to clear text field and images after adding or update category
  clearFields() {
    categoryNameCtrl.clear();
    selectedImage = null;
    imgXFile = null;
    categoryForUpdate = null;
  }
}
