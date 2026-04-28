import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/user_login.dart';

class BottomNav extends StatefulWidget {
  final int activePage;
  const BottomNav(this.activePage, {super.key});

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  UserLogin userLogin = UserLogin();
  String? role;

  @override
  void initState() {
    super.initState();
    _checkRole();
  }

  Future<void> _checkRole() async {
    var user = await userLogin.getUserLogin();
    if (mounted) {
      setState(() {
        role = user.role;
      });
    }
  }

  void _onTap(int index) {
    if (index == widget.activePage)
      return; // Jangan pindah jika sudah di halaman yang sama

    if (role == "admin") {
      switch (index) {
        case 0:
          Navigator.pushReplacementNamed(context, '/dashboard');
          break;
        case 1:
          Navigator.pushReplacementNamed(context, '/kasir');
          break;
      }
    } else {
      // Role User - Sesuaikan dengan rute di main.dart kamu
      switch (index) {
        case 0:
          Navigator.pushReplacementNamed(context, '/dashboard');
          break;
        case 1:
          // Halaman Katalog (PesanView)
          Navigator.pushReplacementNamed(context, '/pesan');
          break;
        case 2:
          // Halaman History
          Navigator.pushReplacementNamed(context, '/history');
          break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final labelStyle = GoogleFonts.plusJakartaSans(
      fontSize: 11,
      fontWeight: FontWeight.bold,
    );

    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: BottomNavigationBar(
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF556B2F), // Ijo Moklet
        unselectedItemColor: Colors.grey.withOpacity(0.6),
        currentIndex: widget.activePage,
        onTap: _onTap,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: labelStyle,
        unselectedLabelStyle: labelStyle.copyWith(fontWeight: FontWeight.w500),
        elevation: 0,
        items: role == "admin"
            ? const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.dashboard_rounded),
                  label: 'Dashboard',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.inventory_2_outlined),
                  label: 'Stock',
                ),
              ]
            : const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.shopping_bag_outlined),
                  label: 'Pesan',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.history_rounded),
                  label: 'History',
                ),
              ],
      ),
    );
  }
}
