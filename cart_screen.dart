import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../services/db_helper.dart';
import '../services/product_service.dart'; // Untuk fungsi checkout
import '../widgets/tombol_plus_minus.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  DBHelper dbHelper = DBHelper();
  List<Cart> cartList = [];
  int totalPrice = 0;

  @override
  void initState() {
    super.initState();
    _loadCartData();
  }

  // Load data dari SQLite
  Future<void> _loadCartData() async {
    var list = await dbHelper.getCartList();
    int total = 0;
    for (var item in list) {
      total += (item.harga! * item.quantity!);
    }
    setState(() {
      cartList = list;
      totalPrice = total;
    });
  }

  // Fungsi Tambah Qty
  void _addQty(Cart item) async {
    item.quantity = item.quantity! + 1;
    await dbHelper.insert(item); // Update di SQLite
    _loadCartData();
  }

  // Fungsi Kurang Qty
  void _minusQty(Cart item) async {
    if (item.quantity! > 1) {
      item.quantity = item.quantity! - 1;
      await dbHelper.insert(item);
    } else {
      // Kalau qty 1 dipencet minus, hapus dari keranjang
      await dbHelper.deleteCartItem(item.id!);
    }
    _loadCartData();
  }

  // Fungsi Checkout
  void _doCheckout() async {
    if (cartList.isEmpty) return;

    // Mapping data sesuai kebutuhan API (product_id dan qty)
    List<Map<String, dynamic>> items = cartList
        .map((e) => {"product_id": e.id, "qty": e.quantity})
        .toList();

    var res = await ProductService.checkout(items);

    if (res.status == true) {
      // Jika sukses, hapus semua isi keranjang di SQLite
      for (var item in cartList) {
        await dbHelper.deleteCartItem(item.id!);
      }
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Checkout Berhasil!")));
        Navigator.pushReplacementNamed(context, '/dashboard');
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Gagal: ${res.message}")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Keranjang Belanja"),
        backgroundColor: const Color(0xFF556B2F),
        foregroundColor: Colors.white,
      ),
      body: cartList.isEmpty
          ? const Center(child: Text("Keranjangmu kosong nih."))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: cartList.length,
                    itemBuilder: (context, index) {
                      final item = cartList[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: Image.network(
                            item.image ?? '',
                            width: 50,
                            errorBuilder: (c, e, s) => const Icon(Icons.image),
                          ),
                          title: Text(
                            item.namaBarang ?? '-',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text("Rp ${item.harga}"),
                          trailing: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              // Panggil widget tombol plus minus yang kita buat
                              PlusMinusButtons(
                                text: item.quantity.toString(),
                                addQuantity: () => _addQty(item),
                                deleteQuantity: () => _minusQty(item),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () async {
                                  await dbHelper.deleteCartItem(item.id!);
                                  _loadCartData();
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Panel Total Harga & Checkout
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Total Pembayaran:",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "Rp $totalPrice",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF556B2F),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _doCheckout,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF556B2F),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            "CHECKOUT SEKARANG",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
