import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const MarketplaceApp());
}

class MarketplaceApp extends StatelessWidget {
  const MarketplaceApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Anya Shop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.pink,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.pink,
          primary: Colors.pink,
          secondary: Colors.pinkAccent,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.pink,
          foregroundColor: Colors.white,
          elevation: 2,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.pink,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.pink,
            foregroundColor: Colors.white,
          ),
        ),
      ),
      home: const LoginPage(),
    );
  }
}

// ===== MODELS =====
enum UserRole { admin, seller, customer }

enum OrderStatus { pending, processing, shipped, delivered, cancelled }

enum PaymentMethod { cod, bankTransfer, eWallet, creditCard }

enum ShippingMethod { regular, express, sameDay }

class User {
  final String id;
  final String email;
  final String password;
  final String nama;
  final UserRole role;
  final String? telepon;
  final String? alamat;

  User({
    required this.id,
    required this.email,
    required this.password,
    required this.nama,
    required this.role,
    this.telepon,
    this.alamat,
  });
}

class Toko {
  final String id;
  final String sellerId;
  final String nama;
  final String deskripsi;
  final String alamat;
  double rating;
  int totalReviews;
  int totalSales;

  Toko({
    required this.id,
    required this.sellerId,
    required this.nama,
    required this.deskripsi,
    required this.alamat,
    this.rating = 0,
    this.totalReviews = 0,
    this.totalSales = 0,
  });
}

class Produk {
  final String id;
  final String tokoId;
  final String nama;
  final double harga;
  final String kategori;
  final String deskripsi;
  final String gambar;
  int stok;
  int terjual;
  double rating;

  Produk({
    required this.id,
    required this.tokoId,
    required this.nama,
    required this.harga,
    required this.kategori,
    required this.deskripsi,
    required this.gambar,
    required this.stok,
    this.terjual = 0,
    this.rating = 0,
  });
}

class ItemKeranjang {
  final Produk produk;
  final Toko toko;
  int jumlah;

  ItemKeranjang({
    required this.produk,
    required this.toko,
    required this.jumlah,
  });

  double get subtotal => produk.harga * jumlah;
}

class Review {
  final String id;
  final String userId;
  final String userName;
  final String tokoId;
  final String produkId;
  final double rating;
  final String komentar;
  final DateTime tanggal;

  Review({
    required this.id,
    required this.userId,
    required this.userName,
    required this.tokoId,
    required this.produkId,
    required this.rating,
    required this.komentar,
    required this.tanggal,
  });
}

class Pesanan {
  final String id;
  final String customerId;
  final String customerName;
  final List<ItemKeranjang> items;
  final double total;
  final double komisiAdmin;
  final OrderStatus status;
  final PaymentMethod paymentMethod;
  final ShippingMethod shippingMethod;
  final double ongkir;
  final DateTime tanggal;
  final String alamatPengiriman;

  Pesanan({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.items,
    required this.total,
    required this.komisiAdmin,
    required this.status,
    required this.paymentMethod,
    required this.shippingMethod,
    required this.ongkir,
    required this.tanggal,
    required this.alamatPengiriman,
  });
}

class ChatMessage {
  final String id;
  final String senderId;
  final String receiverId;
  final String message;
  final DateTime timestamp;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.message,
    required this.timestamp,
  });
}

// ===== DATA MANAGER =====
class MarketplaceData extends ChangeNotifier {
  static const double KOMISI_ADMIN_PERSEN = 5.0; // 5% komisi

  User? currentUser;

  final List<User> users = [
    User(
      id: '1',
      email: 'admin@marketplace.com',
      password: 'admin123',
      nama: 'Admin',
      role: UserRole.admin,
    ),
    User(
      id: '2',
      email: 'seller1@mail.com',
      password: 'seller123',
      nama: 'Toko Makmur',
      role: UserRole.seller,
      telepon: '081234567890',
      alamat: 'Jakarta',
    ),
    User(
      id: '3',
      email: 'customer@mail.com',
      password: 'customer123',
      nama: 'Budi Santoso',
      role: UserRole.customer,
      telepon: '081234567891',
      alamat: 'Bekasi, Jawa Barat',
    ),
  ];

  final List<Toko> daftarToko = [
    Toko(
      id: 't1',
      sellerId: '2',
      nama: 'Toko Makmur',
      deskripsi: 'Toko sembako terlengkap',
      alamat: 'Jakarta',
      rating: 4.5,
      totalReviews: 120,
      totalSales: 500,
    ),
  ];

  final List<Produk> daftarProduk = [
    Produk(
      id: 'p1',
      tokoId: 't1',
      nama: 'Beras Premium 5kg',
      harga: 65000,
      kategori: 'Sembako',
      deskripsi: 'Beras premium kualitas terbaik',
      gambar: '🌾',
      stok: 50,
      terjual: 25,
      rating: 4.8,
    ),
    Produk(
      id: 'p2',
      tokoId: 't1',
      nama: 'Minyak Goreng 2L',
      harga: 35000,
      kategori: 'Sembako',
      deskripsi: 'Minyak goreng berkualitas',
      gambar: '🛢️',
      stok: 30,
      terjual: 40,
      rating: 4.5,
    ),
  ];

  final List<ItemKeranjang> keranjang = [];
  final List<Pesanan> daftarPesanan = [];
  final List<Review> daftarReview = [];
  final List<ChatMessage> daftarChat = [];

  User? login(String email, String password) {
    try {
      currentUser = users.firstWhere(
            (user) => user.email == email && user.password == password,
      );
      notifyListeners();
      return currentUser;
    } catch (e) {
      return null;
    }
  }

  bool register(String email, String password, String nama, UserRole role,
      {String? telepon, String? alamat}) {
    if (users.any((user) => user.email == email)) {
      return false;
    }

    final newUser = User(
      id: 'u${users.length + 1}',
      email: email,
      password: password,
      nama: nama,
      role: role,
      telepon: telepon,
      alamat: alamat,
    );

    users.add(newUser);

    // Jika seller, buat toko otomatis
    if (role == UserRole.seller) {
      daftarToko.add(Toko(
        id: 't${daftarToko.length + 1}',
        sellerId: newUser.id,
        nama: 'Toko $nama',
        deskripsi: 'Toko baru',
        alamat: alamat ?? 'Indonesia',
      ));
    }

    notifyListeners();
    return true;
  }

  void logout() {
    currentUser = null;
    keranjang.clear();
    notifyListeners();
  }

  // PRODUK MANAGEMENT
  void tambahProduk(Produk produk) {
    daftarProduk.add(produk);
    notifyListeners();
  }

  void editProduk(String id, Produk produkBaru) {
    final index = daftarProduk.indexWhere((p) => p.id == id);
    if (index != -1) {
      daftarProduk[index] = produkBaru;
      notifyListeners();
    }
  }

  void hapusProduk(String id) {
    daftarProduk.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  List<Produk> getProdukByToko(String tokoId) {
    return daftarProduk.where((p) => p.tokoId == tokoId).toList();
  }

  Toko? getTokoById(String tokoId) {
    try {
      return daftarToko.firstWhere((t) => t.id == tokoId);
    } catch (e) {
      return null;
    }
  }

  Toko? getTokoByUser(String userId) {
    try {
      return daftarToko.firstWhere((t) => t.sellerId == userId);
    } catch (e) {
      return null;
    }
  }

  // KERANJANG
  void tambahKeKeranjang(Produk produk, int jumlah) {
    final toko = getTokoById(produk.tokoId);
    if (toko == null || produk.stok < jumlah) return;

    final itemAda = keranjang.cast<ItemKeranjang?>().firstWhere(
          (item) => item?.produk.id == produk.id,
      orElse: () => null,
    );

    if (itemAda == null) {
      keranjang.add(ItemKeranjang(
        produk: produk,
        toko: toko,
        jumlah: jumlah,
      ));
    } else {
      itemAda.jumlah += jumlah;
    }
    notifyListeners();
  }

  void hapusItemKeranjang(int index) {
    keranjang.removeAt(index);
    notifyListeners();
  }

  void updateJumlahItem(int index, int jumlahBaru) {
    if (jumlahBaru <= 0) {
      keranjang.removeAt(index);
    } else if (jumlahBaru <= keranjang[index].produk.stok) {
      keranjang[index].jumlah = jumlahBaru;
    }
    notifyListeners();
  }

  double get totalBelanja {
    return keranjang.fold(0.0, (sum, item) => sum + item.subtotal);
  }

  int get jumlahItemKeranjang {
    return keranjang.fold(0, (sum, item) => sum + item.jumlah);
  }

  // CHECKOUT
  void checkout(PaymentMethod payment, ShippingMethod shipping, double ongkir) {
    if (currentUser == null || keranjang.isEmpty) return;

    final total = totalBelanja + ongkir;
    final komisi = total * (KOMISI_ADMIN_PERSEN / 100);

    final pesanan = Pesanan(
      id: 'o${daftarPesanan.length + 1}',
      customerId: currentUser!.id,
      customerName: currentUser!.nama,
      items: List.from(keranjang),
      total: total,
      komisiAdmin: komisi,
      status: OrderStatus.pending,
      paymentMethod: payment,
      shippingMethod: shipping,
      ongkir: ongkir,
      tanggal: DateTime.now(),
      alamatPengiriman: currentUser!.alamat ?? 'Alamat tidak tersedia',
    );

    daftarPesanan.add(pesanan);

    // Update stok produk
    for (var item in keranjang) {
      item.produk.stok -= item.jumlah;
      item.produk.terjual += item.jumlah;
    }

    keranjang.clear();
    notifyListeners();
  }

  // ADMIN & SELLER FUNCTIONS
  List<Pesanan> getPesananByToko(String tokoId) {
    return daftarPesanan.where((pesanan) {
      return pesanan.items.any((item) => item.produk.tokoId == tokoId);
    }).toList();
  }

  Map<String, dynamic> getSellerStatistics(String tokoId) {
    final pesanan = getPesananByToko(tokoId);
    final produk = getProdukByToko(tokoId);

    double totalPendapatan = 0;
    int totalPenjualan = 0;

    for (var order in pesanan) {
      for (var item in order.items) {
        if (item.produk.tokoId == tokoId) {
          totalPendapatan += item.subtotal;
          totalPenjualan += item.jumlah;
        }
      }
    }

    final komisi = totalPendapatan * (KOMISI_ADMIN_PERSEN / 100);
    final pendapatanBersih = totalPendapatan - komisi;

    return {
      'totalProduk': produk.length,
      'totalPenjualan': totalPenjualan,
      'totalPendapatan': totalPendapatan,
      'komisiAdmin': komisi,
      'pendapatanBersih': pendapatanBersih,
      'jumlahPesanan': pesanan.length,
    };
  }

  Map<String, dynamic> getAdminStatistics() {
    double totalKomisi = 0;
    int totalTransaksi = daftarPesanan.length;

    for (var order in daftarPesanan) {
      totalKomisi += order.komisiAdmin;
    }

    return {
      'totalSeller': daftarToko.length,
      'totalProduk': daftarProduk.length,
      'totalTransaksi': totalTransaksi,
      'totalKomisi': totalKomisi,
      'totalCustomer': users.where((u) => u.role == UserRole.customer).length,
    };
  }

  // REVIEW
  void tambahReview(Review review) {
    daftarReview.add(review);

    // Update rating toko
    final reviewsToko = daftarReview.where((r) => r.tokoId == review.tokoId).toList();
    final avgRating = reviewsToko.fold(0.0, (sum, r) => sum + r.rating) / reviewsToko.length;

    final toko = getTokoById(review.tokoId);
    if (toko != null) {
      toko.rating = avgRating;
      toko.totalReviews = reviewsToko.length;
    }

    notifyListeners();
  }

  List<Review> getReviewsByToko(String tokoId) {
    return daftarReview.where((r) => r.tokoId == tokoId).toList();
  }

  // CHAT
  void kirimPesan(String receiverId, String message) {
    if (currentUser == null) return;

    daftarChat.add(ChatMessage(
      id: 'c${daftarChat.length + 1}',
      senderId: currentUser!.id,
      receiverId: receiverId,
      message: message,
      timestamp: DateTime.now(),
    ));
    notifyListeners();
  }

  List<ChatMessage> getChatWith(String userId) {
    if (currentUser == null) return [];

    return daftarChat.where((chat) {
      return (chat.senderId == currentUser!.id && chat.receiverId == userId) ||
          (chat.senderId == userId && chat.receiverId == currentUser!.id);
    }).toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }
}

// ===== LOGIN PAGE =====
class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _data = MarketplaceData();
  bool _isLogin = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.pink.shade300, Colors.pink.shade600],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shopping_bag,
                      size: 80,
                      color: Colors.pink,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Anya Shop',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.pink.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isLogin ? 'Silakan Login' : 'Daftar Akun Baru',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 32),
                    TextField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        prefixIcon: const Icon(Icons.email),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _handleAuth,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          _isLogin ? 'Login' : 'Daftar',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () {
                        setState(() => _isLogin = !_isLogin);
                      },
                      child: Text(
                        _isLogin
                            ? 'Belum punya akun? Daftar'
                            : 'Sudah punya akun? Login',
                      ),
                    ),
                    if (_isLogin) ...[
                      const Divider(height: 32),
                      Text(
                        'Demo Akun:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildDemoButton('Admin', 'admin@marketplace.com', 'admin123'),
                      _buildDemoButton('Seller', 'seller1@mail.com', 'seller123'),
                      _buildDemoButton('Customer', 'customer@mail.com', 'customer123'),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDemoButton(String role, String email, String password) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: OutlinedButton(
        onPressed: () {
          _emailController.text = email;
          _passwordController.text = password;
        },
        child: Text('$role: $email'),
      ),
    );
  }

  void _handleAuth() {
    if (_isLogin) {
      final user = _data.login(_emailController.text, _passwordController.text);
      if (user != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomePage(data: _data),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email atau password salah')),
        );
      }
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RegisterPage(data: _data),
        ),
      );
    }
  }
}

// ===== REGISTER PAGE =====
class RegisterPage extends StatefulWidget {
  final MarketplaceData data;

  const RegisterPage({Key? key, required this.data}) : super(key: key);

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _namaController = TextEditingController();
  final _teleponController = TextEditingController();
  final _alamatController = TextEditingController();
  UserRole _selectedRole = UserRole.customer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun Baru')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<UserRole>(
              value: _selectedRole,
              decoration: InputDecoration(
                labelText: 'Daftar Sebagai',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: UserRole.customer,
                  child: Text('Pembeli'),
                ),
                DropdownMenuItem(
                  value: UserRole.seller,
                  child: Text('Penjual'),
                ),
              ],
              onChanged: (value) {
                setState(() => _selectedRole = value!);
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _namaController,
              decoration: InputDecoration(
                labelText: _selectedRole == UserRole.seller ? 'Nama Toko' : 'Nama Lengkap',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _teleponController,
              decoration: InputDecoration(
                labelText: 'Nomor Telepon',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _alamatController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Alamat',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _handleRegister,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Daftar', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  void _handleRegister() {
    if (_namaController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon lengkapi data')),
      );
      return;
    }

    final success = widget.data.register(
      _emailController.text,
      _passwordController.text,
      _namaController.text,
      _selectedRole,
      telepon: _teleponController.text,
      alamat: _alamatController.text,
    );

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registrasi berhasil! Silakan login'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email sudah terdaftar')),
      );
    }
  }
}

// ===== HOME PAGE =====
class HomePage extends StatefulWidget {
  final MarketplaceData data;

  const HomePage({Key? key, required this.data}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.data,
      builder: (context, _) {
        final user = widget.data.currentUser!;

        Widget body;
        List<BottomNavigationBarItem> navItems;

        switch (user.role) {
          case UserRole.admin:
            body = _buildAdminView();
            navItems = const [
              BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
              BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Toko'),
              BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Users'),
            ];
            break;
          case UserRole.seller:
            body = _buildSellerView();
            navItems = const [
              BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
              BottomNavigationBarItem(icon: Icon(Icons.inventory), label: 'Produk'),
              BottomNavigationBarItem(icon: Icon(Icons.receipt), label: 'Pesanan'),
            ];
            break;
          case UserRole.customer:
            body = _buildCustomerView();
            navItems = const [
              BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Belanja'),
              BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Keranjang'),
              BottomNavigationBarItem(icon: Icon(Icons.receipt), label: 'Pesanan'),
            ];
            break;
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('Anya Shop - ${user.nama}'),
            actions: [
              if (user.role == UserRole.customer)
                Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.shopping_cart),
                      onPressed: () => setState(() => _selectedIndex = 1),
                    ),
                    if (widget.data.jumlahItemKeranjang > 0)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            '${widget.data.jumlahItemKeranjang}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () {
                  widget.data.logout();
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginPage()),
                  );
                },
              ),
            ],
          ),
          body: body,
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) => setState(() => _selectedIndex = index),
            items: navItems,
          ),
        );
      },
    );
  }

  Widget _buildAdminView() {
    switch (_selectedIndex) {
      case 0:
        return AdminDashboard(data: widget.data);
      case 1:
        return AdminTokoList(data: widget.data);
      case 2:
        return AdminUserList(data: widget.data);
      default:
        return AdminDashboard(data: widget.data);
    }
  }

  Widget _buildSellerView() {
    switch (_selectedIndex) {
      case 0:
        return SellerDashboard(data: widget.data);
      case 1:
        return SellerProdukPage(data: widget.data);
      case 2:
        return SellerPesananPage(data: widget.data);
      default:
        return SellerDashboard(data: widget.data);
    }
  }

  Widget _buildCustomerView() {
    switch (_selectedIndex) {
      case 0:
        return CustomerShopPage(data: widget.data);
      case 1:
        return CustomerKeranjangPage(data: widget.data);
      case 2:
        return CustomerPesananPage(data: widget.data);
      default:
        return CustomerShopPage(data: widget.data);
    }
  }
}

// ===== ADMIN DASHBOARD =====
class AdminDashboard extends StatelessWidget {
  final MarketplaceData data;

  const AdminDashboard({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final stats = data.getAdminStatistics();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dashboard Admin',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.pink.shade700,
            ),
          ),
          const SizedBox(height: 24),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: [
              _buildStatCard(
                'Total Seller',
                '${stats['totalSeller']}',
                Icons.store,
                Colors.blue,
              ),
              _buildStatCard(
                'Total Produk',
                '${stats['totalProduk']}',
                Icons.inventory,
                Colors.green,
              ),
              _buildStatCard(
                'Total Transaksi',
                '${stats['totalTransaksi']}',
                Icons.receipt,
                Colors.orange,
              ),
              _buildStatCard(
                'Total Komisi',
                'Rp ${(stats['totalKomisi'] as double).toStringAsFixed(0)}',
                Icons.money,
                Colors.purple,
              ),
              _buildStatCard(
                'Total Customer',
                '${stats['totalCustomer']}',
                Icons.people,
                Colors.pink,
              ),
              _buildStatCard(
                'Komisi Rate',
                '${MarketplaceData.KOMISI_ADMIN_PERSEN}%',
                Icons.percent,
                Colors.teal,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          // gradient: LinearGradient(
          //   begin: Alignment.topLeft,
          //   end: Alignment.bottomRight,
          //   colors: [color.shade300, color.shade600],
          // ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: Colors.white),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===== ADMIN TOKO LIST =====
class AdminTokoList extends StatelessWidget {
  final MarketplaceData data;

  const AdminTokoList({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: data.daftarToko.length,
      itemBuilder: (context, index) {
        final toko = data.daftarToko[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.pink.shade100,
              child: Text(toko.nama[0], style: const TextStyle(color: Colors.pink)),
            ),
            title: Text(toko.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${toko.alamat}\nRating: ${toko.rating.toStringAsFixed(1)} ⭐ | ${toko.totalSales} terjual'),
            isThreeLine: true,
            trailing: IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TokoDetailPage(data: data, toko: toko),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

// ===== ADMIN USER LIST =====
class AdminUserList extends StatelessWidget {
  final MarketplaceData data;

  const AdminUserList({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: data.users.length,
      itemBuilder: (context, index) {
        final user = data.users[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _getRoleColor(user.role),
              child: Icon(_getRoleIcon(user.role), color: Colors.white),
            ),
            title: Text(user.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${user.email}\nRole: ${_getRoleText(user.role)}'),
            isThreeLine: true,
          ),
        );
      },
    );
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return Colors.red;
      case UserRole.seller:
        return Colors.blue;
      case UserRole.customer:
        return Colors.green;
    }
  }

  IconData _getRoleIcon(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return Icons.admin_panel_settings;
      case UserRole.seller:
        return Icons.store;
      case UserRole.customer:
        return Icons.person;
    }
  }

  String _getRoleText(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.seller:
        return 'Seller';
      case UserRole.customer:
        return 'Customer';
    }
  }
}

// ===== SELLER DASHBOARD =====
class SellerDashboard extends StatelessWidget {
  final MarketplaceData data;

  const SellerDashboard({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final toko = data.getTokoByUser(data.currentUser!.id);
    if (toko == null) return const Center(child: Text('Toko tidak ditemukan'));

    final stats = data.getSellerStatistics(toko.id);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    toko.nama,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(toko.deskripsi),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.star, color: Colors.amber, size: 20),
                      const SizedBox(width: 4),
                      Text('${toko.rating.toStringAsFixed(1)} (${toko.totalReviews} review)'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Statistik Penjualan',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: [
              _buildStatCard(
                'Total Produk',
                '${stats['totalProduk']}',
                Icons.inventory,
                Colors.blue,
              ),
              _buildStatCard(
                'Total Penjualan',
                '${stats['totalPenjualan']}',
                Icons.shopping_bag,
                Colors.green,
              ),
              _buildStatCard(
                'Pendapatan Kotor',
                'Rp ${(stats['totalPendapatan'] as double).toStringAsFixed(0)}',
                Icons.attach_money,
                Colors.purple,
              ),
              _buildStatCard(
                'Komisi Admin',
                'Rp ${(stats['komisiAdmin'] as double).toStringAsFixed(0)}',
                Icons.payment,
                Colors.orange,
              ),
              _buildStatCard(
                'Pendapatan Bersih',
                'Rp ${(stats['pendapatanBersih'] as double).toStringAsFixed(0)}',
                Icons.account_balance_wallet,
                Colors.teal,
              ),
              _buildStatCard(
                'Jumlah Pesanan',
                '${stats['jumlahPesanan']}',
                Icons.receipt,
                Colors.pink,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          // gradient: LinearGradient(
          //   begin: Alignment.topLeft,
          //   end: Alignment.bottomRight,
          //   // colors: [color.shade300, color.shade600],
          // ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.white),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===== SELLER PRODUK PAGE =====
class SellerProdukPage extends StatelessWidget {
  final MarketplaceData data;

  const SellerProdukPage({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final toko = data.getTokoByUser(data.currentUser!.id);
    if (toko == null) return const Center(child: Text('Toko tidak ditemukan'));

    final produkList = data.getProdukByToko(toko.id);

    return Scaffold(
      body: produkList.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 100, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Belum ada produk',
              style: TextStyle(fontSize: 20, color: Colors.grey[600]),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: produkList.length,
        itemBuilder: (context, index) {
          final produk = produkList[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Text(produk.gambar, style: const TextStyle(fontSize: 40)),
              title: Text(produk.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                'Rp ${produk.harga.toStringAsFixed(0)}\nStok: ${produk.stok} | Terjual: ${produk.terjual}',
              ),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () {
                      _showEditProdukDialog(context, produk);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      _showDeleteConfirmation(context, produk);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showTambahProdukDialog(context, toko.id);
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Produk'),
      ),
    );
  }

  void _showTambahProdukDialog(BuildContext context, String tokoId) {
    final namaController = TextEditingController();
    final hargaController = TextEditingController();
    final kategoriController = TextEditingController();
    final deskripsiController = TextEditingController();
    final stokController = TextEditingController();
    String selectedEmoji = '📦';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Tambah Produk Baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () {
                    _showEmojiPicker(context, (emoji) {
                      setState(() => selectedEmoji = emoji);
                    });
                  },
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.pink.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(selectedEmoji, style: const TextStyle(fontSize: 48)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: namaController,
                  decoration: const InputDecoration(labelText: 'Nama Produk'),
                ),
                TextField(
                  controller: hargaController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Harga'),
                ),
                TextField(
                  controller: kategoriController,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                ),
                TextField(
                  controller: deskripsiController,
                  decoration: const InputDecoration(labelText: 'Deskripsi'),
                  maxLines: 2,
                ),
                TextField(
                  controller: stokController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Stok'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final produk = Produk(
                  id: 'p${data.daftarProduk.length + 1}',
                  tokoId: tokoId,
                  nama: namaController.text,
                  harga: double.tryParse(hargaController.text) ?? 0,
                  kategori: kategoriController.text,
                  deskripsi: deskripsiController.text,
                  gambar: selectedEmoji,
                  stok: int.tryParse(stokController.text) ?? 0,
                );
                data.tambahProduk(produk);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Produk berhasil ditambahkan'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditProdukDialog(BuildContext context, Produk produk) {
    final namaController = TextEditingController(text: produk.nama);
    final hargaController = TextEditingController(text: produk.harga.toString());
    final kategoriController = TextEditingController(text: produk.kategori);
    final deskripsiController = TextEditingController(text: produk.deskripsi);
    final stokController = TextEditingController(text: produk.stok.toString());
    String selectedEmoji = produk.gambar;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Edit Produk'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () {
                    _showEmojiPicker(context, (emoji) {
                      setState(() => selectedEmoji = emoji);
                    });
                  },
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.pink.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(selectedEmoji, style: const TextStyle(fontSize: 48)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: namaController,
                  decoration: const InputDecoration(labelText: 'Nama Produk'),
                ),
                TextField(
                  controller: hargaController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Harga'),
                ),
                TextField(
                  controller: kategoriController,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                ),
                TextField(
                  controller: deskripsiController,
                  decoration: const InputDecoration(labelText: 'Deskripsi'),
                  maxLines: 2,
                ),
                TextField(
                  controller: stokController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Stok'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final produkBaru = Produk(
                  id: produk.id,
                  tokoId: produk.tokoId,
                  nama: namaController.text,
                  harga: double.tryParse(hargaController.text) ?? produk.harga,
                  kategori: kategoriController.text,
                  deskripsi: deskripsiController.text,
                  gambar: selectedEmoji,
                  stok: int.tryParse(stokController.text) ?? produk.stok,
                  terjual: produk.terjual,
                  rating: produk.rating,
                );
                data.editProduk(produk.id, produkBaru);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Produk berhasil diupdate'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Produk produk) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Yakin ingin menghapus ${produk.nama}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              data.hapusProduk(produk.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Produk berhasil dihapus'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showEmojiPicker(BuildContext context, Function(String) onSelect) {
    final emojis = ['📦', '🌾', '🛢️', '🍚', '🥛', '🧃', '🍜', '🥚', '🧼',
      '🍎', '🍊', '🍌', '🥕', '🥦', '🍞', '🧀', '🍖', '🐟',
      '☕', '🍵', '🧂', '🍯', '🧴', '🧻', '🧽', '🪒'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pilih Emoji'),
        content: SizedBox(
          width: double.maxFinite,
          child: GridView.builder(
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: emojis.length,
            itemBuilder: (context, index) {
              return InkWell(
                onTap: () {
                  onSelect(emojis[index]);
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.pink.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(emojis[index], style: const TextStyle(fontSize: 32)),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ===== SELLER PESANAN PAGE =====
class SellerPesananPage extends StatelessWidget {
  final MarketplaceData data;

  const SellerPesananPage({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final toko = data.getTokoByUser(data.currentUser!.id);
    if (toko == null) return const Center(child: Text('Toko tidak ditemukan'));

    final pesananList = data.getPesananByToko(toko.id);

    if (pesananList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_outlined, size: 100, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Belum ada pesanan',
              style: TextStyle(fontSize: 20, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: pesananList.length,
      itemBuilder: (context, index) {
        final pesanan = pesananList[index];
        final itemsToko = pesanan.items.where((item) => item.produk.tokoId == toko.id).toList();
        final totalToko = itemsToko.fold(0.0, (sum, item) => sum + item.subtotal);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ExpansionTile(
            title: Text(
              'Order #${pesanan.id}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${pesanan.customerName} • ${_getStatusText(pesanan.status)}\nRp ${totalToko.toStringAsFixed(0)}',
            ),
            leading: CircleAvatar(
              backgroundColor: _getStatusColor(pesanan.status),
              child: Icon(_getStatusIcon(pesanan.status), color: Colors.white),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...itemsToko.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text(item.produk.gambar, style: const TextStyle(fontSize: 24)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text('${item.produk.nama} x${item.jumlah}'),
                          ),
                          Text(
                            'Rp ${item.subtotal.toStringAsFixed(0)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    )),
                    const Divider(),
                    Text('Tanggal: ${pesanan.tanggal.toString().substring(0, 16)}'),
                    Text('Pembayaran: ${_getPaymentText(pesanan.paymentMethod)}'),
                    Text('Pengiriman: ${_getShippingText(pesanan.shippingMethod)}'),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.processing:
        return Colors.blue;
      case OrderStatus.shipped:
        return Colors.purple;
      case OrderStatus.delivered:
        return Colors.green;
      case OrderStatus.cancelled:
        return Colors.red;
    }
  }

  IconData _getStatusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Icons.pending;
      case OrderStatus.processing:
        return Icons.sync;
      case OrderStatus.shipped:
        return Icons.local_shipping;
      case OrderStatus.delivered:
        return Icons.check_circle;
      case OrderStatus.cancelled:
        return Icons.cancel;
    }
  }

  String _getStatusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Menunggu';
      case OrderStatus.processing:
        return 'Diproses';
      case OrderStatus.shipped:
        return 'Dikirim';
      case OrderStatus.delivered:
        return 'Selesai';
      case OrderStatus.cancelled:
        return 'Dibatalkan';
    }
  }

  String _getPaymentText(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cod:
        return 'COD';
      case PaymentMethod.bankTransfer:
        return 'Transfer Bank';
      case PaymentMethod.eWallet:
        return 'E-Wallet';
      case PaymentMethod.creditCard:
        return 'Kartu Kredit';
    }
  }

  String _getShippingText(ShippingMethod method) {
    switch (method) {
      case ShippingMethod.regular:
        return 'Reguler';
      case ShippingMethod.express:
        return 'Express';
      case ShippingMethod.sameDay:
        return 'Same Day';
    }
  }
}

// ===== CUSTOMER SHOP PAGE =====
class CustomerShopPage extends StatelessWidget {
  final MarketplaceData data;

  const CustomerShopPage({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: data.daftarProduk.length,
      itemBuilder: (context, index) {
        final produk = data.daftarProduk[index];
        final toko = data.getTokoById(produk.tokoId);

        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            onTap: () {
              _showDetailProduk(context, produk, toko);
            },
            borderRadius: BorderRadius.circular(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.pink.shade50,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        produk.gambar,
                        style: const TextStyle(fontSize: 64),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        produk.nama,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        toko?.nama ?? 'Toko',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.amber, size: 14),
                          const SizedBox(width: 2),
                          Text(
                            '${produk.rating.toStringAsFixed(1)} | ${produk.terjual} terjual',
                            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Rp ${produk.harga.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.pink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Stok: ${produk.stok}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDetailProduk(BuildContext context, Produk produk, Toko? toko) {
    int jumlah = 1;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    produk.gambar,
                    style: const TextStyle(fontSize: 80),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    produk.nama,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () {
                      if (toko != null) {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TokoDetailPage(data: data, toko: toko),
                          ),
                        );
                      }
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.store, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          toko?.nama ?? 'Toko',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        if (toko != null) ...[
                          const SizedBox(width: 8),
                          Icon(Icons.star, color: Colors.amber, size: 16),
                          Text(' ${toko.rating.toStringAsFixed(1)}'),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    produk.deskripsi,
                    style: TextStyle(color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Rp ${produk.harga.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.pink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Stok tersedia: ${produk.stok} | ${produk.terjual} terjual',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: () {
                          if (jumlah > 1) {
                            setModalState(() => jumlah--);
                          }
                        },
                        icon: const Icon(Icons.remove_circle_outline, color: Colors.pink),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.pink),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$jumlah',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          if (jumlah < produk.stok) {
                            setModalState(() => jumlah++);
                          }
                        },
                        icon: const Icon(Icons.add_circle_outline, color: Colors.pink),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            if (toko != null) {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChatPage(
                                    data: data,
                                    sellerId: toko.sellerId,
                                    sellerName: toko.nama,
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.chat),
                          label: const Text('Chat'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            data.tambahKeKeranjang(produk, jumlah);
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${produk.nama} ditambahkan ke keranjang',
                                ),
                                duration: const Duration(seconds: 2),
                                backgroundColor: Colors.green,
                              ),
                            );
                          },
                          icon: const Icon(Icons.shopping_cart),
                          label: const Text('Keranjang'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ===== CUSTOMER KERANJANG PAGE =====
class CustomerKeranjangPage extends StatelessWidget {
  final MarketplaceData data;

  const CustomerKeranjangPage({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (data.keranjang.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 100, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Keranjang Kosong',
              style: TextStyle(fontSize: 20, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: data.keranjang.length,
            itemBuilder: (context, index) {
              final item = data.keranjang[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.store, size: 14, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(
                            item.toko.nama,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                      Row(
                        children: [
                          Text(
                            item.produk.gambar,
                            style: const TextStyle(fontSize: 48),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.produk.nama,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Rp ${item.produk.harga.toStringAsFixed(0)}',
                                  style: const TextStyle(color: Colors.pink),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    IconButton(
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      icon: const Icon(Icons.remove_circle, size: 24, color: Colors.pink),
                                      onPressed: () {
                                        data.updateJumlahItem(
                                          index,
                                          item.jumlah - 1,
                                        );
                                      },
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      child: Text(
                                        '${item.jumlah}',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      icon: const Icon(Icons.add_circle, size: 24, color: Colors.pink),
                                      onPressed: () {
                                        if (item.jumlah < item.produk.stok) {
                                          data.updateJumlahItem(
                                            index,
                                            item.jumlah + 1,
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  data.hapusItemKeranjang(index);
                                },
                              ),
                              Text(
                                'Rp ${item.subtotal.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ],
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
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.3),
                spreadRadius: 1,
                blurRadius: 5,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: SafeArea(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Belanja:',
                      style: TextStyle(fontSize: 18),
                    ),
                    Text(
                      'Rp ${data.totalBelanja.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.pink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      _showCheckoutDialog(context);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Checkout',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showCheckoutDialog(BuildContext context) {
    PaymentMethod selectedPayment = PaymentMethod.cod;
    ShippingMethod selectedShipping = ShippingMethod.regular;
    double ongkir = 10000;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          // Hitung ongkir berdasarkan metode pengiriman
          switch (selectedShipping) {
            case ShippingMethod.regular:
              ongkir = 10000;
              break;
            case ShippingMethod.express:
              ongkir = 25000;
              break;
            case ShippingMethod.sameDay:
              ongkir = 50000;
              break;
          }

          final total = data.totalBelanja + ongkir;
          final komisi = total * (MarketplaceData.KOMISI_ADMIN_PERSEN / 100);

          return AlertDialog(
            title: const Text('Checkout'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Metode Pembayaran:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButton<PaymentMethod>(
                    value: selectedPayment,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(
                        value: PaymentMethod.cod,
                        child: Text('COD (Cash on Delivery)'),
                      ),
                      DropdownMenuItem(
                        value: PaymentMethod.bankTransfer,
                        child: Text('Transfer Bank'),
                      ),
                      DropdownMenuItem(
                        value: PaymentMethod.eWallet,
                        child: Text('E-Wallet (GoPay, OVO, Dana)'),
                      ),
                      DropdownMenuItem(
                        value: PaymentMethod.creditCard,
                        child: Text('Kartu Kredit/Debit'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() => selectedPayment = value!);
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Metode Pengiriman:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButton<ShippingMethod>(
                    value: selectedShipping,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(
                        value: ShippingMethod.regular,
                        child: Text('Reguler (3-5 hari) - Rp 10.000'),
                      ),
                      DropdownMenuItem(
                        value: ShippingMethod.express,
                        child: Text('Express (1-2 hari) - Rp 25.000'),
                      ),
                      DropdownMenuItem(
                        value: ShippingMethod.sameDay,
                        child: Text('Same Day - Rp 50.000'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() => selectedShipping = value!);
                    },
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Subtotal:'),
                      Text('Rp ${data.totalBelanja.toStringAsFixed(0)}'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Ongkir:'),
                      Text('Rp ${ongkir.toStringAsFixed(0)}'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Komisi Admin (${MarketplaceData.KOMISI_ADMIN_PERSEN}%):',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      Text(
                        'Rp ${komisi.toStringAsFixed(0)}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        'Rp ${total.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.pink,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () {
                  data.checkout(selectedPayment, selectedShipping, ongkir);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Pesanan berhasil! Terima kasih.'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                child: const Text('Bayar'),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ===== CUSTOMER PESANAN PAGE =====
class CustomerPesananPage extends StatelessWidget {
  final MarketplaceData data;

  const CustomerPesananPage({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final pesananList = data.daftarPesanan
        .where((p) => p.customerId == data.currentUser!.id)
        .toList()
      ..sort((a, b) => b.tanggal.compareTo(a.tanggal));

    if (pesananList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_outlined, size: 100, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Belum ada pesanan',
              style: TextStyle(fontSize: 20, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: pesananList.length,
      itemBuilder: (context, index) {
        final pesanan = pesananList[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ExpansionTile(
            title: Text(
              'Order #${pesanan.id}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${pesanan.tanggal.toString().substring(0, 16)}\n${_getStatusText(pesanan.status)}',
            ),
            leading: CircleAvatar(
              backgroundColor: _getStatusColor(pesanan.status),
              child: Icon(_getStatusIcon(pesanan.status), color: Colors.white),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...pesanan.items.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text(item.produk.gambar, style: const TextStyle(fontSize: 24)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${item.produk.nama} x${item.jumlah}'),
                                Text(
                                  item.toko.nama,
                                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'Rp ${item.subtotal.toStringAsFixed(0)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    )),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal:'),
                        Text('Rp ${(pesanan.total - pesanan.ongkir).toStringAsFixed(0)}'),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Ongkir:'),
                        Text('Rp ${pesanan.ongkir.toStringAsFixed(0)}'),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(
                          'Rp ${pesanan.total.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.pink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Pembayaran: ${_getPaymentText(pesanan.paymentMethod)}'),
                    Text('Pengiriman: ${_getShippingText(pesanan.shippingMethod)}'),
                    Text('Alamat: ${pesanan.alamatPengiriman}'),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.processing:
        return Colors.blue;
      case OrderStatus.shipped:
        return Colors.purple;
      case OrderStatus.delivered:
        return Colors.green;
      case OrderStatus.cancelled:
        return Colors.red;
    }
  }

  IconData _getStatusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Icons.pending;
      case OrderStatus.processing:
        return Icons.sync;
      case OrderStatus.shipped:
        return Icons.local_shipping;
      case OrderStatus.delivered:
        return Icons.check_circle;
      case OrderStatus.cancelled:
        return Icons.cancel;
    }
  }

  String _getStatusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Menunggu Konfirmasi';
      case OrderStatus.processing:
        return 'Sedang Diproses';
      case OrderStatus.shipped:
        return 'Dalam Pengiriman';
      case OrderStatus.delivered:
        return 'Pesanan Selesai';
      case OrderStatus.cancelled:
        return 'Dibatalkan';
    }
  }

  String _getPaymentText(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cod:
        return 'COD';
      case PaymentMethod.bankTransfer:
        return 'Transfer Bank';
      case PaymentMethod.eWallet:
        return 'E-Wallet';
      case PaymentMethod.creditCard:
        return 'Kartu Kredit';
    }
  }

  String _getShippingText(ShippingMethod method) {
    switch (method) {
      case ShippingMethod.regular:
        return 'Reguler (3-5 hari)';
      case ShippingMethod.express:
        return 'Express (1-2 hari)';
      case ShippingMethod.sameDay:
        return 'Same Day';
    }
  }
}

// ===== TOKO DETAIL PAGE =====
class TokoDetailPage extends StatelessWidget {
  final MarketplaceData data;
  final Toko toko;

  const TokoDetailPage({Key? key, required this.data, required this.toko}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final produkList = data.getProdukByToko(toko.id);
    final reviews = data.getReviewsByToko(toko.id);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(toko.nama),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Produk', icon: Icon(Icons.inventory)),
              Tab(text: 'Review', icon: Icon(Icons.star)),
            ],
          ),
        ),
        body: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.pink.shade50,
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.pink.shade200,
                        child: Text(
                          toko.nama[0],
                          style: const TextStyle(fontSize: 32, color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              toko.nama,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              toko.deskripsi,
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                                const SizedBox(width: 4),
                                Text(toko.alamat, style: TextStyle(color: Colors.grey[600])),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem('Rating', '${toko.rating.toStringAsFixed(1)} ⭐'),
                      _buildStatItem('Produk', '${produkList.length}'),
                      _buildStatItem('Terjual', '${toko.totalSales}'),
                      _buildStatItem('Review', '${toko.totalReviews}'),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // Tab Produk
                  produkList.isEmpty
                      ? Center(
                    child: Text(
                      'Belum ada produk',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  )
                      : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.7,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: produkList.length,
                    itemBuilder: (context, index) {
                      final produk = produkList[index];
                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: InkWell(
                          onTap: () {
                            // Bisa menambahkan detail produk di sini
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.pink.shade50,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(12),
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      produk.gambar,
                                      style: const TextStyle(fontSize: 48),
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      produk.nama,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Rp ${produk.harga.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: Colors.pink,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        Icon(Icons.star, color: Colors.amber, size: 12),
                                        const SizedBox(width: 2),
                                        Text(
                                          '${produk.rating.toStringAsFixed(1)} | ${produk.terjual} terjual',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  // Tab Review
                  reviews.isEmpty
                      ? Center(
                    child: Text(
                      'Belum ada review',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  )
                      : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: reviews.length,
                    itemBuilder: (context, index) {
                      final review = reviews[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: Colors.pink.shade100,
                                    child: Text(
                                      review.userName[0],
                                      style: const TextStyle(color: Colors.pink),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          review.userName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Row(
                                          children: List.generate(
                                            5,
                                                (i) => Icon(
                                              i < review.rating
                                                  ? Icons.star
                                                  : Icons.star_border,
                                              color: Colors.amber,
                                              size: 16,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    review.tanggal.toString().substring(0, 10),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(review.komentar),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.pink,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }
}

// ===== CHAT PAGE =====
class ChatPage extends StatefulWidget {
  final MarketplaceData data;
  final String sellerId;
  final String sellerName;

  const ChatPage({
    Key? key,
    required this.data,
    required this.sellerId,
    required this.sellerName,
  }) : super(key: key);

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                widget.sellerName[0],
                style: const TextStyle(color: Colors.pink),
              ),
            ),
            const SizedBox(width: 12),
            Text(widget.sellerName),
          ],
        ),
      ),
      body: AnimatedBuilder(
        animation: widget.data,
        builder: (context, _) {
          final messages = widget.data.getChatWith(widget.sellerId);

          return Column(
            children: [
              Expanded(
                child: messages.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Mulai percakapan',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )
                    : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe = message.senderId == widget.data.currentUser!.id;

                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.7,
                        ),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.pink : Colors.grey[300],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              message.message,
                              style: TextStyle(
                                color: isMe ? Colors.white : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              message.timestamp.toString().substring(11, 16),
                              style: TextStyle(
                                fontSize: 10,
                                color: isMe ? Colors.white70 : Colors.grey[600],
                              ),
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
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      spreadRadius: 1,
                      blurRadius: 5,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          decoration: InputDecoration(
                            hintText: 'Ketik pesan...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                          ),
                          maxLines: null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      FloatingActionButton(
                        onPressed: () {
                          if (_messageController.text.trim().isNotEmpty) {
                            widget.data.kirimPesan(
                              widget.sellerId,
                              _messageController.text.trim(),
                            );
                            _messageController.clear();
                            Future.delayed(const Duration(milliseconds: 100), () {
                              _scrollController.animateTo(
                                _scrollController.position.maxScrollExtent,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOut,
                              );
                            });
                          }
                        },
                        mini: true,
                        child: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}