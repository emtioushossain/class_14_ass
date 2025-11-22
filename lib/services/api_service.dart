import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ApiService {
  static const String baseUrl = 'http://35.73.30.144:2008/api/v1';

  static Future<List<Product>> getProducts() async {
    final res = await http.get(Uri.parse('$baseUrl/ReadProduct'));

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);

      if (body is List) {
        return body.map((e) => Product.fromJson(e)).toList();
      } else if (body is Map && body['data'] is List) {
        return (body['data'] as List)
            .map((e) => Product.fromJson(e))
            .toList();
      }
    }

    throw Exception("Failed to load");
  }

  static Future<void> createProduct(Product p) async {
    final res = await http.post(
      Uri.parse('$baseUrl/CreateProduct'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(p.toJson()),
    );

    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception("Create failed");
    }
  }

  static Future<void> updateProduct(String id, Product p) async {
    final res = await http.post(
      Uri.parse('$baseUrl/UpdateProduct/$id'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(p.toJson()),
    );

    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception("Update failed");
    }
  }

  static Future<void> deleteProduct(String id) async {
    final res = await http.get(Uri.parse('$baseUrl/DeleteProduct/$id'));

    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception("Delete failed");
    }
  }
}
