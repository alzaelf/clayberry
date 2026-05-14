import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';
import 'auth_service.dart';

class ProductService {
  static const String _baseUrl = 'https://task.itprojects.web.id/api';

  static Future<List<ProductModel>> getProducts() async {
    try {
      String? token = await AuthService.getToken();

      if (token == null) {
        print('Token tidak ditemukan');
        return [];
      }


      final response = await http.get(
        Uri.parse('$_baseUrl/products'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token', 
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        print(response.body);
        List<dynamic> productList = responseData['data']['products'];
        return productList.map((json) => ProductModel.fromJson(json)).toList();
      } else {
        print('Gagal load produk: ${response.body}');
        return [];
      }
    } catch (e) {
      print('Error get products: $e');
      return [];
    }
  }

  static Future<bool> addProduct(String name, int price, String description) async {
    try {
      String? token = await AuthService.getToken();

      if (token == null) {
        print('Token tidak ditemukan');
        return false;
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/products'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token', 
        },
        body: jsonEncode({
          'name': name,
          'price': price,
          'description': description,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        print('Gagal tambah produk: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error add product: $e');
      return false;
    }
  }

  static Future<bool> submitTugas(String name, int price, String description, String githubUrl) async {
    try {
      String? token = await AuthService.getToken();

      if (token == null) {
        print('Token tidak ditemukan');
        return false;
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/products/submit'), 
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token', 
        },
        body: jsonEncode({
          'name': name,
          'price': price,
          'description': description,
          'github_url': githubUrl,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        print('Gagal submit tugas: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error submit tugas: $e');
      return false;
    }
  }

  static Future<bool> deleteProduct(int id) async {
  try {
    String? token = await AuthService.getToken();

    if (token == null) {
      print('Token tidak ditemukan');
      return false;
    }

    final response = await http.delete(
      Uri.parse('$_baseUrl/products/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200 ||
        response.statusCode == 204) {

      return true;

    } else {

      print('Gagal delete produk: ${response.body}');
      return false;
    }

  } catch (e) {

    print('Error delete produk: $e');
    return false;

  }
}
}