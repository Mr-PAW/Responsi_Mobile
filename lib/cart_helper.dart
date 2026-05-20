import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class CartHelper {
  static const String _cartKey = 'cart_items';

  /// Returns the full cart list. Each item is a Map with at least:
  /// { 'id', 'title', 'price', 'thumbnail' }
  Future<List<Map<String, dynamic>>> getCartItems() async {
    final prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_cartKey);
    if (raw == null || raw.isEmpty) return [];
    final List<dynamic> decoded = json.decode(raw);
    return decoded.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  /// Adds a product to the cart. Silently ignores duplicates (same id).
  Future<void> addToCart(Map<String, dynamic> product) async {
    final items = await getCartItems();
    final alreadyIn = items.any((e) => e['id'] == product['id']);
    if (!alreadyIn) {
      items.add({
        'id': product['id'],
        'title': product['title'],
        'price': product['price'],
        'thumbnail': product['thumbnail'],
      });
      await _save(items);
    }
  }

  /// Removes the item with the given id from the cart.
  Future<void> removeFromCart(int id) async {
    final items = await getCartItems();
    items.removeWhere((e) => e['id'] == id);
    await _save(items);
  }

  /// Returns true if the product with [id] is already in the cart.
  Future<bool> isInCart(int id) async {
    final items = await getCartItems();
    return items.any((e) => e['id'] == id);
  }

  /// Clears the entire cart.
  Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartKey);
  }

  Future<void> _save(List<Map<String, dynamic>> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cartKey, json.encode(items));
  }
}
