import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../services/db_helper.dart';

class CartProvider with ChangeNotifier {
  final DBHelper _db = DBHelper();
  List<Cart> _cartList = [];
  int _totalPrice = 0;

  List<Cart> get cartList => _cartList;
  int get counter => _cartList.length;
  int get totalPrice => _totalPrice;

  Future<void> getData() async {
    _cartList = await _db.getCartList();
    _totalPrice = 0;
    for (var item in _cartList) {
      _totalPrice += (item.harga! * item.quantity!);
    }
    notifyListeners(); // Hanya panggil sekali setelah data siap
  }
}
