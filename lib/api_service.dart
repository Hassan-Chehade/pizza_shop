import 'package:http/http.dart' as http;
import 'dart:convert';
import 'models.dart';

class ApiService {
  // Change this when you deploy to Render
  // For local testing: http://localhost:3000
  // For production: https://your-render-url.onrender.com
  static const String baseUrl = 'http://localhost:3000';

  // ── Pizzas ──
  static Future<List<Pizza>> fetchPizzas() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/pizzas'));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Pizza.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load pizzas');
      }
    } catch (e) {
      throw Exception('Error fetching pizzas: $e');
    }
  }

  // ── Sizes ──
  static Future<List<PizzaSize>> fetchSizes() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/sizes'));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => PizzaSize.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load sizes');
      }
    } catch (e) {
      throw Exception('Error fetching sizes: $e');
    }
  }

  // ── Crusts ──
  static Future<List<Crust>> fetchCrusts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/crusts'));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Crust.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load crusts');
      }
    } catch (e) {
      throw Exception('Error fetching crusts: $e');
    }
  }

  // ── Toppings ──
  static Future<List<Topping>> fetchToppings() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/toppings'));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Topping.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load toppings');
      }
    } catch (e) {
      throw Exception('Error fetching toppings: $e');
    }
  }

  // ── Health Check ──
  static Future<bool> checkConnection() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/api/health'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}