import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../core/constants/cloudinary_config.dart';
import '../../core/utils/app_exception.dart';
import '../../core/utils/poster_validator.dart';

class CloudinaryUploadResult {
  const CloudinaryUploadResult({required this.url, required this.publicId});
  final String url;
  final String publicId;
}

/// Upload gambar via unsigned upload preset. Tidak memakai API Secret.
/// Menghapus aset lama TIDAK dilakukan dari aplikasi (butuh signature/secret);
/// lakukan lewat dashboard atau lingkungan tepercaya.
class CloudinaryService {
  Future<CloudinaryUploadResult> uploadImage(Uint8List bytes) async {
    if (!CloudinaryConfig.isConfigured) {
      throw const AppException(
          'Cloudinary belum dikonfigurasi (cloud name / upload preset). '
          'Isi lalu jalankan ulang aplikasi sepenuhnya.');
    }
    final invalid = PosterValidator.validate(bytes);
    if (invalid != null) throw AppException(invalid);
    final ext = PosterValidator.detectExtension(bytes)!;

    final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/${CloudinaryConfig.cloudName}/image/upload');
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = CloudinaryConfig.uploadPreset
      ..files.add(http.MultipartFile.fromBytes('file', bytes,
          filename: 'poster.$ext'));

    final streamed =
        await request.send().timeout(const Duration(seconds: 60));
    final body = await streamed.stream.bytesToString();

    if (streamed.statusCode != 200) {
      String detail = '';
      try {
        detail = (jsonDecode(body)['error']?['message'] as String?) ?? '';
      } catch (_) {}
      throw AppException(_explain(streamed.statusCode, detail));
    }

    final json = jsonDecode(body) as Map<String, dynamic>;
    final url = json['secure_url'] as String?;
    final publicId = json['public_id'] as String?;
    if (url == null || publicId == null) {
      throw const AppException('Respons Cloudinary tidak valid.');
    }
    return CloudinaryUploadResult(url: url, publicId: publicId);
  }

  String _explain(int code, String detail) {
    final d = detail.toLowerCase();
    if (d.contains('preset')) {
      return 'Upload preset bermasalah ($detail). Pastikan nama benar dan '
          'Signing mode = Unsigned.';
    }
    if (d.contains('cloud_name') || d.contains('cloud name')) {
      return 'Cloud name tidak valid ($detail).';
    }
    if (d.contains('api key') || d.contains('api_key')) {
      return 'Upload ditolak ($detail). Biasanya upload preset kosong/salah '
          'atau bukan Unsigned.';
    }
    return 'Upload poster gagal (HTTP $code'
        '${detail.isEmpty ? '' : ': $detail'}).';
  }
}
