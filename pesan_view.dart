import 'package:badges/badges.dart' as badges;
import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';
import '../services/db_helper.dart';
import '../widgets/bottom_nav.dart';
import 'cart_screen.dart';

class PesanView extends StatefulWidget {
  const PesanView({super.key});
  @override
  State<PesanView> createState() => _PesanViewState();
}

class _PesanViewState extends State<PesanView> {
  final DBHelper _dbHelper = DBHelper();
  List<ProductModel>? _products;
  int _cartCounter = 0;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
    _updateBadge();
  }

  _fetchProducts() async {
    try {
      var result = await ProductService.getProductUser();
      if (result.status == true && result.data != null) {
        setState(() {
          _products = List<ProductModel>.from(result.data!);
        });
      } else {
        setState(() => _products = []);
      }
    } catch (e) {
      setState(() => _products = []);
    }
  }

  _updateBadge() async {
    var list = await _dbHelper.getCartList();
    setState(() {
      _cartCounter = list.length;
    });
  }

  void _saveToCart(int index) async {
    if (_products == null) return;
    var p = _products![index];

    var detail = await _dbHelper.getCartListDetail(p.id!);
    int qty = 1;

    if (detail != null && detail.isNotEmpty) {
      qty = (detail[0].quantity ?? 0) + 1;
    }

    await _dbHelper.insert(
      Cart(
        id: p.id,
        namaBarang: p.namaBarang, // Pakai namaBarang
        harga: p.harga,
        deskripsi: p.deskripsi,
        quantity: qty,
        image: p.image,
      ),
    );

    _updateBadge();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${p.namaBarang} ditambahkan'),
        duration: const Duration(milliseconds: 700),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF556B2F),
        foregroundColor: Colors.white,
        title: const Text('Katalog Produk'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 15, top: 8),
            child: badges.Badge(
              badgeContent: Text(
                '$_cartCounter',
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
              child: IconButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => const CartScreen()),
                ).then((_) => _updateBadge()),
                icon: const Icon(Icons.shopping_cart),
              ),
            ),
          ),
        ],
      ),
      body: _products == null
          ? const Center(child: CircularProgressIndicator())
          : _products!.isEmpty
          ? const Center(child: Text("Kosong"))
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: _products!.length,
              itemBuilder: (context, index) {
                final item = _products![index];
                return Card(
                  child: ListTile(
                    leading: Image.network(
                      item.image ?? '',
                      width: 50,
                      errorBuilder: (c, e, s) => const Icon(Icons.image),
                    ),
                    title: Text(item.namaBarang ?? '-'), // Pakai namaBarang
                    subtitle: Text("Rp ${item.harga}"),
                    trailing: ElevatedButton(
                      onPressed: () => _saveToCart(index),
                      child: const Text("Add"),
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: const BottomNav(1),
    );
  }
}
