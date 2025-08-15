import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// ===== MODEL =====
class Menu {
  final String nama;
  final String gambar;
  final double harga;

  Menu({required this.nama, required this.gambar, required this.harga});
}

class Pesanan {
  final Menu menu;
  int jumlah;

  Pesanan({required this.menu, this.jumlah = 1});

  double get totalHarga => menu.harga * jumlah;
}

// ===== APP =====
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Pemesanan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.orange),
      home: const SplashScreen(),
    );
  }
}

// ===== SPLASH SCREEN =====
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MenuView()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFE5B4), Color(0xFFFFB347)], // peach → apricot
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("🤜🍽️ 🥂🤛", style: TextStyle(fontSize: 80)),
              const SizedBox(height: 20),
              const Text(
                "Selamat Datang di caffe saya",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 151, 126, 14),
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===== MENU VIEW =====
class MenuView extends StatefulWidget {
  const MenuView({super.key});

  @override
  State<MenuView> createState() => _MenuViewState();
}

class _MenuViewState extends State<MenuView> {
  final List<Menu> daftarMenu = [
    Menu(nama: "Bubur Ayam", gambar: "lib/assets/buburayam.jpg", harga: 13000),
    Menu(nama: "Chicken Wings", gambar: "lib/assets/chickenwings.jpg", harga: 20000),
    Menu(nama: "Matcha", gambar: "lib/assets/matcha.jpg", harga: 15000),
    Menu(nama: "Aneka Jus Sehat", gambar: "lib/assets/anekajussehat.jpg", harga: 7000),
    Menu(nama: "Mie Ayam", gambar: "lib/assets/mieayam.jpg", harga: 10000),
  ];

  final List<Pesanan> keranjang = [];

  void tambahPesanan(Menu menu) {
    setState(() {
      final index = keranjang.indexWhere((p) => p.menu.nama == menu.nama);
      if (index >= 0) {
        keranjang[index].jumlah++;
      } else {
        keranjang.add(Pesanan(menu: menu));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color.fromARGB(255, 240, 177, 130), Color.fromARGB(255, 248, 196, 123)], // pastel oren → krem
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 50),
            const Text(
              "🤜Ayo Order Makananya🤛",
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 211, 247, 81)),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: daftarMenu.length,
                itemBuilder: (context, index) {
                  final menu = daftarMenu[index];
                  return Card(
                    color: const Color.fromARGB(255, 248, 245, 245).withOpacity(0.9),
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(menu.gambar,
                            width: 60, height: 60, fit: BoxFit.cover),
                      ),
                      title: Text(menu.nama,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("Rp ${menu.harga.toStringAsFixed(0)}"),
                      trailing: IconButton(
                        icon: const Icon(Icons.add_circle, color: Color(0xFFFFB347)),
                        onPressed: () => tambahPesanan(menu),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFFFB347),
        child: const Icon(Icons.shopping_cart),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PesananView(keranjang: keranjang),
            ),
          );
        },
      ),
    );
  }
}

// ===== PESANAN VIEW =====
class PesananView extends StatefulWidget {
  final List<Pesanan> keranjang;

  const PesananView({super.key, required this.keranjang});

  @override
  State<PesananView> createState() => _PesananViewState();
}

class _PesananViewState extends State<PesananView> {
  void editJumlah(Pesanan p) {
    final controller = TextEditingController(text: p.jumlah.toString());
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Jumlah"),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: "Jumlah"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () {
              final newJumlah = int.tryParse(controller.text) ?? p.jumlah;
              setState(() {
                p.jumlah = newJumlah > 0 ? newJumlah : 1;
              });
              Navigator.pop(context);
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalMenu = widget.keranjang.length;
    int totalPesanan = widget.keranjang.fold(0, (sum, p) => sum + p.jumlah);
    double totalHargaSemua = widget.keranjang.fold(0, (sum, p) => sum + p.totalHarga);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 150, 98, 26),
        title: const Text("Pesanan Anda"),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color.fromARGB(255, 226, 187, 114), Color.fromARGB(255, 230, 170, 124)], // peach → pastel oren
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: widget.keranjang.length,
                itemBuilder: (context, index) {
                  final p = widget.keranjang[index];
                  return Card(
                    color: Colors.white.withOpacity(0.9),
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          p.menu.gambar,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(p.menu.nama,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Harga: Rp ${p.menu.harga.toStringAsFixed(0)}"),
                          Text("Jumlah: ${p.jumlah}"),
                          Text("Total Harga Menu: Rp ${p.totalHarga.toStringAsFixed(0)}"),
                        ],
                      ),
                      trailing: Wrap(
                        spacing: 4,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => editJumlah(p),
                          ),
                          IconButton(
                            icon: const Icon(Icons.remove_circle, color: Colors.red),
                            onPressed: () {
                              setState(() {
                                if (p.jumlah > 1) {
                                  p.jumlah--;
                                } else {
                                  widget.keranjang.remove(p);
                                }
                              });
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle, color: Color(0xFFFFB347)),
                            onPressed: () {
                              setState(() {
                                p.jumlah++;
                              });
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.grey),
                            onPressed: () {
                              setState(() {
                                widget.keranjang.remove(p);
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFFB347), Color.fromARGB(255, 189, 157, 99)], // apricot → peach
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    "Total Menu: $totalMenu\nTotal Pesanan: $totalPesanan\nTotal Harga Semua Pesanan: Rp ${totalHargaSemua.toStringAsFixed(0)}",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.white,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}