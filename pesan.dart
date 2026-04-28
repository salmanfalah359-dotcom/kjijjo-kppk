import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/response_data_map.dart';
import '../models/user_login.dart';
import '../services/url.dart' as url;

class PesanService {
  UserLogin userLogin = UserLogin();

  Future<ResponseDataMap> saveToDB(Map<String, dynamic> dataRequest) async {
    var uri = Uri.parse(url.baseUrl + "/user/transaksi");
    var user = await userLogin.getUserLogin();

    if (user.status == false) {
      return ResponseDataMap(status: false, message: 'Anda belum login');
    }

    Map<String, String> headers = {
      "Authorization": "Bearer ${user.token}",
      "Content-Type": "application/json",
    };

    try {
      var response = await http.post(
        uri,
        body: json.encode(dataRequest),
        headers: headers,
      );

      var data = json.decode(response.body);

      if (response.statusCode == 200) {
        return ResponseDataMap(
          status: data["status"],
          message: data["message"],
        );
      } else {
        return ResponseDataMap(
          status: false,
          message: "Gagal menyimpan pesanan",
        );
      }
    } catch (e) {
      return ResponseDataMap(status: false, message: "Terjadi kesalahan: $e");
    }
  }
}
