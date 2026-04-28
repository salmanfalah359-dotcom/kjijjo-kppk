import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/response_data_list.dart';
import '../models/response_data_map.dart';
import '../models/product_model.dart';
import '../models/user_login.dart';
import '../services/url.dart' as url;

class ProductService {
  // 1. GET ALL PRODUCT (Tetap, tidak diubah)
  static Future<ResponseDataList> getProduct() async {
    try {
      var user = await UserLogin().getUserLogin();
      var response = await http.get(
        Uri.parse("${url.baseUrl}/admin/getbarang"),
        headers: {
          "Authorization": 'Bearer ${user.token}',
          "Accept": "application/json",
        },
      );
      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        List<ProductModel> list = (data["data"] as List)
            .map((i) => ProductModel.fromJson(i))
            .toList();
        return ResponseDataList(status: true, message: 'Success', data: list);
      }
      return ResponseDataList(status: false, message: 'Gagal ambil data');
    } catch (e) {
      return ResponseDataList(status: false, message: 'Error: $e');
    }
  }

  // 2. SAVE / UPDATE PRODUCT (Koreksi untuk FormProductView)
  static Future<ResponseDataMap> saveProduct(
    Map<String, String> request,
    File? image,
    int? id, // Menerima int? sesuai widget.item?.id di form
  ) async {
    try {
      var user = await UserLogin().getUserLogin();

      // Mengubah ID menjadi String untuk URL jika tidak null
      String uri = id == null
          ? "${url.baseUrl}/admin/insertbarang"
          : "${url.baseUrl}/admin/updatebarang/${id.toString()}";

      var req = http.MultipartRequest('POST', Uri.parse(uri));
      req.headers.addAll({
        "Authorization": 'Bearer ${user.token}',
        "Accept": "application/json",
      });

      req.fields.addAll(request);

      if (image != null) {
        req.files.add(await http.MultipartFile.fromPath('image', image.path));
      }

      var streamedRes = await req.send();
      var res = await http.Response.fromStream(streamedRes);
      var data = json.decode(res.body);

      return ResponseDataMap(
        status: data["status"] ?? false,
        message: data["message"] ?? "Proses berhasil",
      );
    } catch (e) {
      return ResponseDataMap(status: false, message: "Error Save: $e");
    }
  }

  // 3. DELETE PRODUCT (Tetap)
  static Future<ResponseDataMap> deleteProduct(int id) async {
    try {
      var user = await UserLogin().getUserLogin();
      var res = await http.delete(
        Uri.parse("${url.baseUrl}/admin/hapusbarang/$id"),
        headers: {
          "Authorization": 'Bearer ${user.token}',
          "Accept": "application/json",
        },
      );
      var data = json.decode(res.body);
      return ResponseDataMap(
        status: data["status"] ?? false,
        message: data["message"] ?? "Berhasil hapus",
      );
    } catch (e) {
      return ResponseDataMap(status: false, message: "Error Delete: $e");
    }
  }

  // 4. CHECKOUT (Tetap)
  static Future<ResponseDataMap> checkout(
    List<Map<String, dynamic>> items,
  ) async {
    try {
      var user = await UserLogin().getUserLogin();
      var response = await http.post(
        Uri.parse("${url.baseUrl}/user/transaksi"),
        headers: {
          "Authorization": 'Bearer ${user.token}',
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({"pesan": items}),
      );
      var data = json.decode(response.body);
      return ResponseDataMap(
        status: data["status"] ?? false,
        message: data["message"] ?? "Transaksi gagal",
      );
    } catch (e) {
      return ResponseDataMap(status: false, message: "Error Checkout: $e");
    }
  }

  // 5. GET HISTORY (Tetap)
  static Future<ResponseDataList> getHistory() async {
    try {
      var user = await UserLogin().getUserLogin();
      var res = await http.get(
        Uri.parse("${url.baseUrl}/user/history"),
        headers: {
          "Authorization": 'Bearer ${user.token}',
          "Accept": "application/json",
        },
      );
      var data = json.decode(res.body);
      return ResponseDataList(
        status: data["status"] ?? false,
        message: "Success",
        data: data["data"],
      );
    } catch (e) {
      return ResponseDataList(status: false, message: "Error History: $e");
    }
  }

  // 6. FUNGSI DARI MODUL GURU (Hanya ditambah di bawah)
  static Future<ResponseDataList> getProductUser() async {
    try {
      var user = await UserLogin().getUserLogin();
      if (user.status == false)
        return ResponseDataList(status: false, message: 'anda belum login');

      var res = await http.get(
        Uri.parse("${url.baseUrl}/user/getbarang"),
        headers: {"Authorization": 'Bearer ${user.token}'},
      );

      if (res.statusCode == 200) {
        var data = json.decode(res.body);
        List list = data["data"].map((r) => ProductModel.fromJson(r)).toList();
        return ResponseDataList(
          status: true,
          message: 'success load data',
          data: list,
        );
      }
      return ResponseDataList(
        status: false,
        message: "Gagal: ${res.statusCode}",
      );
    } catch (e) {
      return ResponseDataList(status: false, message: 'Error: $e');
    }
  }
}
