import 'package:penugasan1/services/url.dart' as url;

class Cart {
  final int? id; // ID untuk database lokal (Auto Increment)
  final String? namaBarang;
  final String? deskripsi;
  final String? image;
  final int? harga;
  int? quantity;

  Cart({
    required this.id,
    required this.namaBarang,
    required this.deskripsi,
    required this.image,
    required this.harga,
    required this.quantity,
  });

  factory Cart.fromMap(Map<dynamic, dynamic> data) {
    return Cart(
      id: data['id'],
      namaBarang: data['nama_barang'],
      deskripsi: data['deskripsi'],
      image: data['image'],
      harga: int.tryParse(data['harga'].toString()) ?? 0,
      quantity: data['quantity'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama_barang': namaBarang,
      'deskripsi': deskripsi,
      'image': image,
      'harga': harga,
      'quantity': quantity,
    };
  }

  factory Cart.fromJson(Map<String, dynamic> json) {
    String path = json["image"] ?? "";
    String fullImageUrl = "${url.BaseUrlTanpaApi}/$path".replaceAll(' ', '%20');

    return Cart(
      id: json['id'],
      namaBarang: json['nama_barang'],
      deskripsi: json['deskripsi'],
      image: fullImageUrl,
      harga: int.tryParse(json['harga'].toString()) ?? 0,
      quantity: json['quantity'],
    );
  }
}
