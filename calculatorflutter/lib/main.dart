import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/*
  CATATAN:
  Untuk menjalankan aplikasi ini, Anda perlu menambahkan package 'intl'
  ke file `pubspec.yaml` Anda:

  dependencies:
    flutter:
      sdk: flutter
    intl: ^0.18.1 # (atau versi terbaru)

  Setelah menambahkannya, jalankan `flutter pub get`
*/

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Kasir',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.grey[100],
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
          elevation: 2,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 16.0,
            horizontal: 12.0,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16.0),
          ),
        ),
      ),
      home: const CashierScreen(),
    );
  }
}

class CashierScreen extends StatefulWidget {
  const CashierScreen({super.key});

  @override
  State<CashierScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends State<CashierScreen> {
  // GlobalKey untuk validasi form
  final _formKey = GlobalKey<FormState>();

  // Controllers untuk text fields
  final _tglController = TextEditingController();
  final _namaCustomerController = TextEditingController();
  final _jumlahBeliController = TextEditingController();
  final _hargaSatuanController = TextEditingController();

  // State untuk dropdowns
  String? _selectedKodeBarang;
  String? _selectedCaraBayar;

  // State untuk hasil kalkulasi
  String _namaBarang = '';
  double _totalHarga = 0.0;
  double _diskon = 0.0;
  double _totalBayar = 0.0;
  bool _showResult = false;

  // Format mata uang Rupiah
  final _currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  // Daftar Kategori Barang (Bahan Makanan)
  final Map<String, String> _kategoriBarang = {
    'AG': 'Ayam Geprek',
    'ABR': 'Ayam Bumbu Rujak',
    'AK': 'Ayam Kremesan',
    'ABK': 'Ayam Bumbu Kecap',
    'AL': 'Ayam Laos',
  };

  // Daftar Cara Bayar
  final Map<String, String> _caraBayar = {'T': 'Tunai', 'K': 'Kredit'};

  @override
  void initState() {
    super.initState();
    // Set tanggal hari ini sebagai default
    _tglController.text = DateFormat('dd-MM-yyyy').format(DateTime.now());
  }

  @override
  void dispose() {
    // Clean up controllers
    _tglController.dispose();
    _namaCustomerController.dispose();
    _jumlahBeliController.dispose();
    _hargaSatuanController.dispose();
    super.dispose();
  }

  // Fungsi untuk menampilkan date picker
  Future<void> _pilihTanggal(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        _tglController.text = DateFormat('dd-MM-yyyy').format(picked);
      });
    }
  }

  // Fungsi untuk memproses transaksi
  void _prosesTransaksi() {
    // Validasi form
    if (_formKey.currentState!.validate()) {
      // 1. Ambil nilai dari input
      int jumlah = int.tryParse(_jumlahBeliController.text) ?? 0;
      double harga = double.tryParse(_hargaSatuanController.text) ?? 0.0;
      String kodeBarang = _selectedKodeBarang!;
      String caraBayar = _selectedCaraBayar!;
      String namaBarang = '';

      // 2. Logika Switch..Case untuk menentukan Nama Barang
      switch (kodeBarang) {
        case 'AG':
          namaBarang = _kategoriBarang['AG']!;
          break;
        case 'ABR':
          namaBarang = _kategoriBarang['ABR']!;
          break;
        case 'AK':
          namaBarang = _kategoriBarang['AK']!;
          break;
        case 'ABK':
          namaBarang = _kategoriBarang['ABK']!;
          break;
        case 'AL':
          namaBarang = _kategoriBarang['AL']!;
          break;
        default:
          namaBarang = 'Tidak Dikenali';
      }

      // Kalkulasi Total Harga
      double totalHarga = jumlah * harga;
      double diskon = 0.0;

      // 3. Logika If..Else untuk Diskon
      if (caraBayar == 'T') {
        // Diskon 10% jika Tunai
        diskon = totalHarga * 0.10;
      } else {
        // Tidak ada diskon jika Kredit
        diskon = 0.0;
      }

      // Kalkulasi Total Bayar
      double totalBayar = totalHarga - diskon;

      // 4. Update state untuk menampilkan hasil
      setState(() {
        _namaBarang = namaBarang;
        _totalHarga = totalHarga;
        _diskon = diskon;
        _totalBayar = totalBayar;
        _showResult = true; // Tampilkan kartu hasil
      });

      // Sembunyikan keyboard
      FocusScope.of(context).unfocus();
    }
  }

  // Fungsi untuk mereset form
  void _resetForm() {
    setState(() {
      _formKey.currentState!.reset();
      _namaCustomerController.clear();
      _jumlahBeliController.clear();
      _hargaSatuanController.clear();
      _tglController.text = DateFormat('dd-MM-yyyy').format(DateTime.now());
      _selectedKodeBarang = null;
      _selectedCaraBayar = null;
      _showResult = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Aplikasi Kasir Sederhana')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildCard(
                  title: 'Data Transaksi',
                  child: Column(
                    children: [
                      _buildTanggalField(),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _namaCustomerController,
                        label: 'Nama Customer',
                        hint: 'Masukkan nama customer',
                        icon: Icons.person,
                      ),
                      const SizedBox(height: 12),
                      _buildDropdownKodeBarang(),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _jumlahBeliController,
                        label: 'Jumlah Beli',
                        hint: 'Masukkan jumlah',
                        icon: Icons.shopping_cart,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _hargaSatuanController,
                        label: 'Harga Satuan',
                        hint: 'Masukkan harga',
                        icon: Icons.attach_money,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 12),
                      _buildDropdownCaraBayar(),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Tombol Proses dan Reset
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _prosesTransaksi,
                        child: const Text('Proses'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _resetForm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[600],
                        ),
                        child: const Text('Reset'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Tampilkan hasil jika _showResult adalah true
                if (_showResult) _buildResultCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper widget untuk membuat Card
  Widget _buildCard({required String title, required Widget child}) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  // Helper widget untuk TextFormField Tanggal
  Widget _buildTanggalField() {
    return TextFormField(
      controller: _tglController,
      decoration: InputDecoration(
        labelText: 'Tanggal Transaksi',
        hintText: 'Pilih tanggal',
        prefixIcon: const Icon(Icons.calendar_today),
        suffixIcon: IconButton(
          icon: const Icon(Icons.edit_calendar),
          onPressed: () => _pilihTanggal(context),
        ),
      ),
      readOnly: true,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Tanggal tidak boleh kosong';
        }
        return null;
      },
    );
  }

  // Helper widget untuk TextFormField
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
      ),
      keyboardType: keyboardType,
      // Input formatter untuk angka
      inputFormatters: keyboardType == TextInputType.number
          ? [FilteringTextInputFormatter.digitsOnly]
          : [],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return '$label tidak boleh kosong';
        }
        return null;
      },
    );
  }

  // Helper widget untuk Dropdown Kode Barang
  Widget _buildDropdownKodeBarang() {
    return DropdownButtonFormField<String>(
      value: _selectedKodeBarang,
      decoration: const InputDecoration(
        labelText: 'Kode Barang',
        prefixIcon: Icon(Icons.qr_code),
      ),
      hint: const Text('Pilih kode barang'),
      items: _kategoriBarang.entries.map((entry) {
        return DropdownMenuItem<String>(
          value: entry.key,
          child: Text('${entry.key} - ${entry.value}'),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedKodeBarang = value;
        });
      },
      validator: (value) => value == null ? 'Silakan pilih kode barang' : null,
    );
  }

  // Helper widget untuk Dropdown Cara Bayar
  Widget _buildDropdownCaraBayar() {
    return DropdownButtonFormField<String>(
      value: _selectedCaraBayar,
      decoration: const InputDecoration(
        labelText: 'Cara Bayar',
        prefixIcon: Icon(Icons.payment),
      ),
      hint: const Text('Pilih cara bayar'),
      items: _caraBayar.entries.map((entry) {
        return DropdownMenuItem<String>(
          value: entry.key,
          child: Text('${entry.key} - ${entry.value}'),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedCaraBayar = value;
        });
      },
      validator: (value) => value == null ? 'Silakan pilih cara bayar' : null,
    );
  }

  // Helper widget untuk menampilkan hasil
  Widget _buildResultCard() {
    return _buildCard(
      title: 'Hasil Transaksi',
      child: Column(
        children: [
          _buildResultRow('Nama Barang:', _namaBarang),
          _buildResultRow(
            'Total Harga:',
            _currencyFormatter.format(_totalHarga),
          ),
          _buildResultRow(
            'Diskon:',
            _currencyFormatter.format(_diskon),
            isDiscount: true,
          ),
          const Divider(thickness: 1.5),
          _buildResultRow(
            'Total Bayar:',
            _currencyFormatter.format(_totalBayar),
            isTotal: true,
          ),
        ],
      ),
    );
  }

  // Helper widget untuk baris hasil
  Widget _buildResultRow(
    String label,
    String value, {
    bool isTotal = false,
    bool isDiscount = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[700],
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isTotal
                  ? Colors.indigo
                  : (isDiscount ? Colors.red : Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}
