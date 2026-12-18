import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../config/api_config.dart';
import 'auth_service.dart';

class MenuApiService {
  Future<List<Map<String, dynamic>>> getMenus({
    required int canteenNumber,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/menus')
        .replace(queryParameters: {'nomor_kantin': canteenNumber.toString()});

    final response = await http
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil menu. Kode: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic> ||
        decoded['success'] != true ||
        decoded['data'] is! List) {
      throw Exception('Respons daftar menu tidak valid.');
    }

    return (decoded['data'] as List)
        .map<Map<String, dynamic>>(
          (item) => Map<String, dynamic>.from(item as Map),
        )
        .toList();
  }

  Future<Map<String, dynamic>> createMenu({
    required int canteenNumber,
    required Map<String, dynamic> menu,
    XFile? photo,
  }) async {
    final headers = await _managementHeaders();
    final response = await _sendMultipart(
      uri: Uri.parse('${ApiConfig.baseUrl}/menus'),
      headers: headers,
      fields: _toApiPayload(menu, canteenNumber),
      photo: photo,
    );

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> updateMenu({
    required int id,
    required int canteenNumber,
    required Map<String, dynamic> menu,
    XFile? photo,
  }) async {
    final headers = await _managementHeaders();
    final uri = Uri.parse('${ApiConfig.baseUrl}/menus/$id');
    final payload = _toApiPayload(menu, canteenNumber);
    final response = photo == null
        ? await http
              .put(
                uri,
                headers: {...headers, 'Content-Type': 'application/json'},
                body: jsonEncode(payload),
              )
              .timeout(const Duration(seconds: 15))
        : await _sendMultipart(
            uri: uri,
            headers: headers,
            fields: payload,
            photo: photo,
            method: 'PUT',
          );

    return _handleResponse(response);
  }

  Future<http.Response> _sendMultipart({
    required Uri uri,
    required Map<String, String> headers,
    required Map<String, dynamic> fields,
    required XFile? photo,
    String? method,
  }) async {
    final request = http.MultipartRequest('POST', uri)..headers.addAll(headers);
    request.fields.addAll(
      fields.map((key, value) => MapEntry(key, value?.toString() ?? '')),
    );

    if (method != null) {
      request.fields['_method'] = method;
    }

    if (photo != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'foto',
          await photo.readAsBytes(),
          filename: photo.name,
        ),
      );
    }

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 15),
    );
    return http.Response.fromStream(streamedResponse)
        .timeout(const Duration(seconds: 15));
  }

  Future<void> deleteMenu(int id) async {
    final headers = await _managementHeaders();
    final response = await http
        .delete(Uri.parse('${ApiConfig.baseUrl}/menus/$id'), headers: headers)
        .timeout(const Duration(seconds: 15));

    await _handleResponse(response);
  }

  Future<Map<String, String>> _managementHeaders() async {
    final token = await AuthService.instance.getToken(role: 'pk');

    if (token == null || token.isEmpty) {
      throw Exception('Silakan login kembali sebagai PK untuk mengelola menu.');
    }

    return {'Accept': 'application/json', 'Authorization': 'Bearer $token'};
  }

  Map<String, dynamic> _toApiPayload(
    Map<String, dynamic> menu,
    int canteenNumber,
  ) {
    final rawPrice = menu['price'] ?? menu['harga'] ?? 0;
    final rawStock = menu['stock'] ?? menu['stok'] ?? 0;

    return {
      'nomor_kantin': canteenNumber,
      'nama_menu': (menu['name'] ?? menu['nama_menu'] ?? '').toString(),
      'deskripsi': (menu['description'] ?? menu['deskripsi'])?.toString() ?? '',
      'harga': rawPrice is num
          ? rawPrice
          : double.tryParse(rawPrice.toString()) ?? 0,
      'stok': rawStock is num
          ? rawStock.toInt()
          : int.tryParse(rawStock.toString()) ?? 0,
      'tersedia': menu['available'] ?? menu['tersedia'] ?? true,
    };
  }

  Future<Map<String, dynamic>> _handleResponse(http.Response response) async {
    if (response.statusCode == 401) {
      await AuthService.instance.clearToken(role: 'pk');
      throw Exception('Sesi login berakhir. Silakan login kembali.');
    }

    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        'Respons Laravel tidak valid. Kode: ${response.statusCode}',
      );
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded is! Map<String, dynamic> ||
        decoded['success'] != true) {
      final message = decoded is Map ? decoded['message']?.toString() : null;

      throw Exception(
        message ?? 'Permintaan gagal. Kode: ${response.statusCode}',
      );
    }

    return Map<String, dynamic>.from(decoded);
  }
}
