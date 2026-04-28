import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class FormProductView extends StatefulWidget {
  final String title;
  final ProductModel? item;
  const FormProductView({super.key, required this.title, this.item});
  @override
  State<FormProductView> createState() => _FormProductViewState();
}

class _FormProductViewState extends State<FormProductView> {
  final _fKey = GlobalKey<FormState>();
  final _nC = TextEditingController(),
      _dC = TextEditingController(),
      _sC = TextEditingController(),
      _hC = TextEditingController();
  File? _img;

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      _nC.text = widget.item!.namaBarang!;
      _dC.text = widget.item!.deskripsi!;
      _sC.text = widget.item!.stok.toString();
      _hC.text = widget.item!.harga.toString();
    }
  }

  InputDecoration _inputDeco(String label, IconData icon) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, color: const Color(0xFF556B2F)),
    labelStyle: GoogleFonts.plusJakartaSans(color: Colors.grey[600]),
    floatingLabelStyle: const TextStyle(color: Color(0xFF556B2F)),
    filled: true,
    fillColor: Colors.white,
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(color: Colors.grey[200]!),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: Color(0xFF556B2F), width: 2),
    ),
  );

  Future<void> _save() async {
    if (!_fKey.currentState!.validate()) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) => const Center(
        child: CircularProgressIndicator(color: Color(0xFF556B2F)),
      ),
    );

    var res = await ProductService.saveProduct(
      {
        "nama_barang": _nC.text,
        "deskripsi": _dC.text,
        "stok": _sC.text,
        "harga": _hC.text,
      },
      _img,
      widget.item?.id, // Kirim aslinya saja (int?)
    );

    if (mounted) Navigator.pop(context);

    if (res.status) {
      if (mounted) Navigator.pop(context, true);
    } else {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(res.message!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF9),
      appBar: AppBar(
        title: Text(
          widget.title,
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Form(
        key: _fKey,
        child: ListView(
          padding: const EdgeInsets.all(25),
          children: [
            GestureDetector(
              onTap: () async {
                final p = await ImagePicker().pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 50,
                );
                if (p != null) setState(() => _img = File(p.path));
              },
              child: Container(
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: _img != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.file(_img!, fit: BoxFit.cover),
                      )
                    : (widget.item?.image != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Image.network(
                                widget.item!.image!,
                                fit: BoxFit.cover,
                              ),
                            )
                          : const Icon(
                              Icons.add_a_photo_outlined,
                              size: 40,
                              color: Color(0xFF556B2F),
                            )),
              ),
            ),
            const SizedBox(height: 25),
            TextFormField(
              controller: _nC,
              cursorColor: const Color(0xFF556B2F),
              decoration: _inputDeco(
                "Nama Barang",
                Icons.shopping_bag_outlined,
              ),
              validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _dC,
              cursorColor: const Color(0xFF556B2F),
              decoration: _inputDeco("Deskripsi", Icons.notes),
              maxLines: 3,
              validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _sC,
              cursorColor: const Color(0xFF556B2F),
              decoration: _inputDeco("Stok", Icons.inventory_2_outlined),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _hC,
              cursorColor: const Color(0xFF556B2F),
              decoration: _inputDeco("Harga", Icons.payments_outlined),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
            ),
            const SizedBox(height: 30),
            SizedBox(
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF556B2F),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: _save,
                child: Text(
                  "Simpan Produk",
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
