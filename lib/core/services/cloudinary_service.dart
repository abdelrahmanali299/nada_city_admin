import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:nada_city_admin/core/utils/constants.dart';

class CloudinaryService {
  CloudinaryService();

  Future<List<String>> uploadFiles(
    List<File> files, {
    String? folder,
    String resourceType = "image", // image | video | raw
  }) async {
    try {
      print('uplooooaddd');
      List<String> uploadedUrls = [];

      for (var file in files) {
        final formData = FormData.fromMap({
          'file': await MultipartFile.fromFile(
            file.path,
            filename: file.path.split('/').last,
          ),
          'upload_preset': kCloudinaryUploadPreset,
          'folder': resourceType == 'image'
              ? 'nada_city_images'
              : 'nada_city_videos',
        });

        final res = await Dio().post(
          'https://api.cloudinary.com/v1_1/$kCloudinaryCloudName/$resourceType/upload',
          data: formData,
          options: Options(headers: {'Content-Type': 'multipart/form-data'}),
        );
        print('okkkkkkkkkkkkk');
        uploadedUrls.add(res.data['secure_url']);
      }

      return uploadedUrls;
    } catch (e) {
      log(e.toString());
      throw Exception("خطأ في رفع الملفات");
    }
  }
}
