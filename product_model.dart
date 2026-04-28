import '../services/url.dart' as url;

class ProductModel {
  int? id;
  String? namaBarang, deskripsi, image;
  int? stok, harga;

  ProductModel({
    this.id,
    this.namaBarang,
    this.deskripsi,
    this.stok,
    this.harga,
    this.image,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    String path = json["image"] ?? "";
    String fullImageUrl = "${url.BaseUrlTanpaApi}/$path".replaceAll(' ', '%20');

    return ProductModel(
      id: json['id'],
      namaBarang: json['nama_barang'],
      deskripsi: json['deskripsi'],
      stok: int.tryParse(json['stok'].toString()) ?? 0,
      harga: int.tryParse(json['harga'].toString()) ?? 0,
      image: fullImageUrl,
    );
  }
}
