import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/amiibo_model.dart';

class ApiService {
  static const String baseUrl = 'https://www.amiiboapi.com/api/amiibo';

  Future<List<AmiiboModel>> getAllAmiibos() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);

        final List<dynamic> amiiboList = json['amiibo'];

        return amiiboList.map((item) => AmiiboModel.fromJson(item)).toList();
      } else {
        throw Exception('Gagal memuat data Amiibo');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }
}
