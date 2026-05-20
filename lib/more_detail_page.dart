import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'cart_helper.dart';

class DetailPage extends StatefulWidget {
  final int id;

  DetailPage({required this.id});

  @override
  _DetailPageState createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  Map<String, dynamic>? detailData;
  bool isLoading = true;
  bool _inCart = false;
  bool _cartLoading = false;
  final CartHelper _cartHelper = CartHelper();

  @override
  void initState() {
    super.initState();
    fetchDetail();
  }

  Future<void> fetchDetail() async {
    final response = await http.get(
      Uri.parse('https://dummyjson.com/products/${widget.id}'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final inCart = await _cartHelper.isInCart(data['id']);
      setState(() {
        detailData = data;
        _inCart = inCart;
        isLoading = false;
      });
    } else {
      throw Exception('Gagal load detail');
    }
  }

  Future<void> _toggleCart() async {
    if (detailData == null) return;
    setState(() => _cartLoading = true);

    if (_inCart) {
      await _cartHelper.removeFromCart(detailData!['id']);
      setState(() {
        _inCart = false;
        _cartLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Removed from cart'),
          duration: Duration(seconds: 1),
        ),
      );
    } else {
      await _cartHelper.addToCart(detailData!);
      setState(() {
        _inCart = true;
        _cartLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Added to cart!'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1E1E1E),
      appBar: AppBar(
        title: Text(
          'Detail',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 18,
          ),
        ),
        backgroundColor: Color(0xFF2C2C2C),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: Colors.grey[400]))
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      detailData!['thumbnail'] ?? '',
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 200,
                        color: Colors.grey[800],
                        child: Icon(
                          Icons.broken_image,
                          size: 50,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),

                  //judul
                  Text(
                    detailData!['title'] ?? 'No Title',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 1),

                  //harga
                  Text(
                    '\$${detailData!['price']}',
                    style: TextStyle(
                      fontSize: 23,
                      color: const Color.fromARGB(255, 198, 125, 202),
                    ),
                  ),
                  SizedBox(height: 16),

                  // tambah ke keranjang
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _inCart
                            ? Colors.redAccent[700]
                            : Colors.blueGrey[700],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _cartLoading ? null : _toggleCart,
                      icon: _cartLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Icon(
                              _inCart
                                  ? Icons.remove_shopping_cart
                                  : Icons.add_shopping_cart,
                              color: Colors.white,
                            ),
                      label: Text(
                        _inCart ? 'Remove from Cart' : 'Add to Cart',
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),

                  //deskripsi oi
                  Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: const Color.fromARGB(255, 255, 255, 255),
                      height: 1.5,
                    ),
                  ),
                  Text(
                    detailData!['description'] ?? 'No desc available.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[300],
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
