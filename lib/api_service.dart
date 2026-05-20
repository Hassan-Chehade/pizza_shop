import 'package:http/http.dart' as http;
import 'dart:convert';
import 'models.dart';

class ApiService {
  // Change this when you deploy to Render
  // For local testing: http://localhost:3000
  // For production: https://your-render-url.onrender.com
  static const String baseUrl = 'https://pizza-shop-api-hhsu.onrender.com';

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

  static Future<Pizza> createPizza({
    required String name,
    required double basePrice,
    String? description,
    String? imageUrl,
    int? categoryId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/pizzas'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'description': description,
          'base_price': basePrice,
          'image_url': imageUrl,
          'category_id': categoryId,
        }),
      );

      if (response.statusCode == 201) {
        return Pizza.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to create pizza');
      }
    } catch (e) {
      throw Exception('Error creating pizza: $e');
    }
  }

  static Future<Pizza> updatePizza({
    required int id,
    required String name,
    required double basePrice,
    String? description,
    String? imageUrl,
    int? categoryId,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/pizzas/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'description': description,
          'base_price': basePrice,
          'image_url': imageUrl,
          'category_id': categoryId,
        }),
      );

      if (response.statusCode == 200) {
        return Pizza.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to update pizza');
      }
    } catch (e) {
      throw Exception('Error updating pizza: $e');
    }
  }

  static Future<void> deletePizza(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/pizzas/$id'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete pizza');
      }
    } catch (e) {
      throw Exception('Error deleting pizza: $e');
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

  static Future<PizzaSize> createSize({
    required String name,
    required double price,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/sizes'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'price': price,
        }),
      );

      if (response.statusCode == 201) {
        return PizzaSize.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to create size');
      }
    } catch (e) {
      throw Exception('Error creating size: $e');
    }
  }

  static Future<void> deleteSize(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/sizes/$id'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete size');
      }
    } catch (e) {
      throw Exception('Error deleting size: $e');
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

  static Future<Crust> createCrust({
    required String name,
    required double price,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/crusts'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'price': price,
        }),
      );

      if (response.statusCode == 201) {
        return Crust.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to create crust');
      }
    } catch (e) {
      throw Exception('Error creating crust: $e');
    }
  }

  static Future<void> deleteCrust(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/crusts/$id'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete crust');
      }
    } catch (e) {
      throw Exception('Error deleting crust: $e');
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

  static Future<Topping> createTopping({
    required String name,
    required double price,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/toppings'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'price': price,
        }),
      );

      if (response.statusCode == 201) {
        return Topping.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to create topping');
      }
    } catch (e) {
      throw Exception('Error creating topping: $e');
    }
  }

  static Future<void> deleteTopping(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/toppings/$id'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete topping');
      }
    } catch (e) {
      throw Exception('Error deleting topping: $e');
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