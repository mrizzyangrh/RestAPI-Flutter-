import 'dart:convert';
import 'package:http/http.dart' as http;  
import '../models/mahasiswa.dart';

class ApiServices {
  static const String baseUrl = 'https://api.atmaluhur.ac.id/pmp/mahasiswa'; 

  // 1. GET DATA
  static Future<List<Mahasiswa>> getMahasiswa() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) { 
        final List data = jsonDecode(response.body);
        return data.map((e) => Mahasiswa.fromJson(e)).toList();
      }
      throw Exception("GET gagal: ${response.statusCode}");
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // 2. TAMBAH DATA
  static Future<bool> tambahMahasiswa({
    required int id,
    required String nim,
    required String nama,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: {'Content-Type': 'application/json'}, 
        body: jsonEncode({
          'nim': nim,
          'nama': nama,
        }),
      );
      return response.statusCode >= 200 && response.statusCode < 300; 
    } catch (e) {
      return false; 
    }
  }

  // 3. EDIT DATA (Fungsi baru yang sebelumnya hilang)
  static Future<bool> editMahasiswa({
    required int id,
    required String nim,
    required String nama,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: {'Content-Type': 'application/json'}, 
        body: jsonEncode({
          'nim': nim,
          'nama': nama,
        }),
      );
      return response.statusCode >= 200 && response.statusCode < 300; 
    } catch (e) {
      return false; 
    }
  }

  // 4. DELETE DATA
  static Future<bool> deleteMahasiswa(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/$id'));
      return response.statusCode >= 200 && response.statusCode < 300; 
    } catch (e) {
      return false;
    }
  }
}