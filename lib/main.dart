import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Import ini untuk FilteringTextInputFormatter
import 'package:intl/intl.dart'; // Import ini untuk NumberFormat

void main() {
  runApp(const MyApp());
}

// Custom TextInputFormatter untuk format Rupiah secara real-time
class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    // Jika nilai baru kosong atau hanya berisi "Rp ", kembalikan nilai kosong
    if (newValue.text.isEmpty || newValue.text == 'Rp ') {
      return newValue.copyWith(text: '');
    }

    // Hapus semua karakter non-digit kecuali koma atau titik (untuk desimal, jika diperlukan)
    String cleanText = newValue.text.replaceAll(RegExp(r'[^\d]'), '');

    // Jika teks bersih kosong, kembalikan nilai kosong
    if (cleanText.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Konversi ke double, jika tidak valid set ke 0.0
    double value = double.tryParse(cleanText) ?? 0.0;

    // Format mata uang tanpa desimal
    final formatter = NumberFormat.currency(
        locale: 'id', // Locale Indonesia
        symbol: 'Rp ', // Simbol Rupiah
        decimalDigits: 0, // Tanpa digit desimal
        // customPattern: '#,##0' // Ini digunakan jika ada masalah dengan locale default
    );

    String newText = formatter.format(value);

    // Pastikan kursor berada di akhir teks
    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Budgeting',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Inter', // Menggunakan font Inter
      ),
      home: const SplashScreen(),
      routes: {
        '/home': (context) => const HomePage(),
        '/create_note': (context) => const CreateNotePage(),
        '/note_result': (context) => const NoteResultPage(
              totalMoney: '100.000',
              dayOfWeek: 'Senin',
              necessity: 'Makan Dan Minum',
              details: [
                {'Kebutuhan 1': 'Sarapan (Rp 10.000)'},
                {'Kebutuhan 2': 'Makan Siang (Rp 10.000)'},
                {'Kebutuhan 3': 'Makan Malam (Rp 10.000)'},
              ],
              remainingMoney: '70.000',
              conclusion: 'jadi Senin (Satu Hari) uang anda tersisa sebesar Rp 70.000',
            ),
        '/create_target': (context) => const CreateTargetPage(),
        '/target_result': (context) => const TargetResultPage(
              targetItem: 'Handphone',
              targetPrice: '2.000.000',
              totalMoney: '1.000.000',
              numberOfDays: 'Satu Minggu (Tujuh Hari)',
              necessity: 'Makan Dan Minum',
              details: [
                {'Kebutuhan 1': 'Makan Satu Minggu(Rp 300.000)'},
                {'Kebutuhan 2': 'Bensin Motor(Rp 100.000)'},
                {'Kebutuhan 3': 'Uang Jajan(Rp 500.000)'},
              ],
              remainingMoney: '100.000',
              conclusion:
                  'Jadi dalam satu minggu (Tujuh Hari) uang anda tersisa sebesar Rp 100.000. Untuk mencapai target barang (Handphone) seharga Rp 2.000.000 , anda harus menyisihkan uang anda sebanyak Rp 100.000 dalam kurun waktu (20 Minggu) untuk mencapai target barang (Handphone) yang anda inginkan.',
            ),
      },
    );
  }
}

// Halaman Splash Screen
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigasi ke halaman utama setelah 3 detik
    _navigateToHome();
  }

  _navigateToHome() async {
    await Future.delayed(const Duration(seconds: 3), () {});
    // Memastikan widget masih terpasang sebelum melakukan navigasi
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Gradien latar belakang yang cocok dengan gambar splash screen
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF42A5F5), // Biru terang
              Color(0xFF1976D2), // Biru gelap
            ],
          ),
        ),
        child: const Center(
          child: Text(
            'Budgeting',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              decoration: TextDecoration.underline, // Garis bawah pada teks
            ),
          ),
        ),
      ),
    );
  }
}

// Halaman Beranda (Home Page)
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Budgeting',
          style: TextStyle(
            color: Colors.blue,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0, // Menghilangkan bayangan di AppBar
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_forward, color: Colors.blue),
            onPressed: () {
              // Aksi untuk ikon panah (saat ini tidak ada navigasi lanjutan)
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Fitur Pilihan',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Kartu fitur untuk "Catatan Baru"
                _buildFeatureCard(
                  context,
                  'Catatan Baru',
                  Icons.edit_note, // Ikon pensil untuk catatan
                  Colors.orange, // Warna oranye untuk ikon dan border
                  '/create_note',
                ),
                // Kartu fitur untuk "Target"
                _buildFeatureCard(
                  context,
                  'Target',
                  Icons.track_changes, // Ikon target
                  Colors.green, // Warna hijau untuk ikon dan border
                  '/create_target',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Widget pembangun kartu fitur (Catatan Baru/Target)
  Widget _buildFeatureCard(
    BuildContext context,
    String title,
    IconData icon,
    Color iconColor,
    String routeName,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, routeName);
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.5),
                  spreadRadius: 2,
                  blurRadius: 5,
                  offset: const Offset(0, 3),
                ),
              ],
              border: Border.all(color: iconColor, width: 3), // Border berwarna sesuai ikon
            ),
            child: Icon(
              icon,
              size: 50,
              color: iconColor,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// Halaman Buat Catatan
class CreateNotePage extends StatefulWidget {
  const CreateNotePage({super.key});

  @override
  State<CreateNotePage> createState() => _CreateNotePageState();
}

class _CreateNotePageState extends State<CreateNotePage> {
  final TextEditingController _uangController = TextEditingController();
  final TextEditingController _kebutuhanController = TextEditingController();
  final List<TextEditingController> _detailKebutuhanControllers = [];
  final List<TextEditingController> _hargaDetailControllers = [];
  String? _selectedDay;
  String? _selectedNecessity;

  @override
  void initState() {
    super.initState();
    // Inisialisasi 3 input detail kebutuhan dan harga seperti pada gambar
    for (int i = 0; i < 3; i++) {
      _detailKebutuhanControllers.add(TextEditingController());
      _hargaDetailControllers.add(TextEditingController());
    }
  }

  @override
  void dispose() {
    _uangController.dispose();
    _kebutuhanController.dispose();
    for (var controller in _detailKebutuhanControllers) {
      controller.dispose();
    }
    for (var controller in _hargaDetailControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  // Fungsi untuk menambah input detail kebutuhan secara dinamis
  void _addDetailInput() {
    setState(() {
      _detailKebutuhanControllers.add(TextEditingController());
      _hargaDetailControllers.add(TextEditingController());
    });
  }

  // Fungsi untuk membuat catatan (saat ini hanya navigasi ke halaman hasil)
  void _createNote() {
    // Di sini Anda dapat menambahkan logika untuk menyimpan data catatan
    // dan melakukan perhitungan sebelum menavigasi ke halaman hasil.
    Navigator.pushNamed(context, '/note_result');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Buat Catatan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF42A5F5), // Biru terang sesuai gambar
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Container(
          padding: const EdgeInsets.all(20.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15.0),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.5),
                spreadRadius: 3,
                blurRadius: 7,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Input field untuk uang dengan format Rupiah
              _buildInputField(
                'Uang:',
                'Masukkan Nominal',
                _uangController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  CurrencyInputFormatter(),
                ],
              ),
              _buildDropdownField(
                'Hari/Minggu:',
                'Pilih hari/minggu',
                ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'],
                _selectedDay,
                (String? newValue) {
                  setState(() {
                    _selectedDay = newValue;
                  });
                },
              ),
              _buildDropdownField(
                'Kebutuhan:',
                'Masukkan Kebutuhan',
                ['Makan dan Minum', 'Transportasi', 'Hiburan', 'Belanja', 'Lain-lain'],
                _selectedNecessity,
                (String? newValue) {
                  setState(() {
                    _selectedNecessity = newValue;
                  });
                },
              ),
              const SizedBox(height: 20),
              const Text(
                'Rincian:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),
              // Daftar input detail kebutuhan yang dinamis
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(), // Nonaktifkan scroll ListView
                itemCount: _detailKebutuhanControllers.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: _detailKebutuhanControllers[index],
                            decoration: InputDecoration(
                              hintText: 'Kebutuhan ${index + 1}',
                              border: const OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(10.0)),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor: Colors.grey[200],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _hargaDetailControllers[index],
                            keyboardType: TextInputType.number, // Hanya menerima angka
                            inputFormatters: [ // Terapkan formatter untuk harga
                              FilteringTextInputFormatter.digitsOnly,
                              CurrencyInputFormatter(),
                            ],
                            decoration: InputDecoration(
                              hintText: 'Harga:',
                              border: const OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(10.0)),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor: Colors.grey[200],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: ElevatedButton(
                  onPressed: _addDetailInput,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green, // Warna tombol hijau
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  ),
                  child: const Text(
                    'Tambah',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Center(
                child: ElevatedButton(
                  onPressed: _createNote,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1976D2), // Warna tombol biru gelap
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.0),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                  ),
                  child: const Text(
                    'Buat',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget pembangun input field teks dengan parameter keyboardType dan inputFormatters
  Widget _buildInputField(String label, String hint, TextEditingController controller,
      {TextInputType keyboardType = TextInputType.text,
      List<TextInputFormatter>? inputFormatters}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            keyboardType: keyboardType, // Terapkan keyboardType
            inputFormatters: inputFormatters, // Terapkan inputFormatters
            decoration: InputDecoration(
              hintText: hint,
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(10.0)),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[200],
              contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  // Widget pembangun dropdown field
  Widget _buildDropdownField(
    String label,
    String hint,
    List<String> items,
    String? selectedValue,
    ValueChanged<String?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: selectedValue,
            hint: Text(hint),
            decoration: InputDecoration(
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(10.0)),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[200],
              contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            ),
            items: items.map((String item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(item),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

// Halaman Hasil Catatan
class NoteResultPage extends StatelessWidget {
  final String totalMoney;
  final String dayOfWeek;
  final String necessity;
  final List<Map<String, String>> details;
  final String remainingMoney;
  final String conclusion;

  const NoteResultPage({
    super.key,
    required this.totalMoney,
    required this.dayOfWeek,
    required this.necessity,
    required this.details,
    required this.remainingMoney,
    required this.conclusion,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Buat Catatan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF42A5F5), // Biru terang sesuai gambar
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Container(
          padding: const EdgeInsets.all(20.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15.0),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.5),
                spreadRadius: 3,
                blurRadius: 7,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  'Hasil',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                ),
              ),
              const Divider(height: 30, thickness: 1),
              _buildResultRow('Total Uang:', 'Rp $totalMoney'),
              _buildResultRow('Hari/Minggu:', '$dayOfWeek (Satu hari)'),
              _buildResultRow('Kebutuhan:', necessity),
              const SizedBox(height: 10),
              const Text(
                'Rincian Kebutuhan (Dalam Satu Hari):',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),
              // Menampilkan rincian kebutuhan
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: details.length,
                itemBuilder: (context, index) {
                  final entry = details[index].entries.first;
                  return _buildResultRow(entry.key, entry.value);
                },
              ),
              const Divider(height: 30, thickness: 1),
              _buildResultRow('Sisa Uang:', 'Rp $remainingMoney',
                  isBoldValue: true, valueColor: Colors.blue),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.yellow[100],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.yellow[700]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kesimpulan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      conclusion,
                      style: const TextStyle(
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildActionButton('Simpan', Colors.green, () {
                    // Aksi untuk tombol Simpan
                  }),
                  _buildActionButton('Edit', Colors.deepPurple, () {
                    Navigator.pop(context); // Kembali ke halaman edit
                  }),
                  _buildActionButton('Keluar', Colors.red, () {
                    Navigator.popUntil(context, ModalRoute.withName('/home')); // Kembali ke Home
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget pembangun baris hasil (label dan nilai)
  Widget _buildResultRow(String label, String value,
      {bool isBoldValue = false, Color valueColor = Colors.black87}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBoldValue ? FontWeight.bold : FontWeight.normal,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  // Widget pembangun tombol aksi (Simpan, Edit, Keluar)
  Widget _buildActionButton(String text, Color color, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 16),
      ),
    );
  }
}

// Halaman Buat Target
class CreateTargetPage extends StatefulWidget {
  const CreateTargetPage({super.key});

  @override
  State<CreateTargetPage> createState() => _CreateTargetPageState();
}

class _CreateTargetPageState extends State<CreateTargetPage> {
  final TextEditingController _barangController = TextEditingController();
  final TextEditingController _hargaBarangController = TextEditingController();
  final TextEditingController _uangController = TextEditingController();
  final TextEditingController _kebutuhanController = TextEditingController();
  final List<TextEditingController> _detailKebutuhanControllers = [];
  final List<TextEditingController> _hargaDetailControllers = [];
  String? _selectedDay;
  String? _selectedNecessity;

  @override
  void initState() {
    super.initState();
    // Inisialisasi 3 input detail kebutuhan dan harga seperti pada gambar
    for (int i = 0; i < 3; i++) {
      _detailKebutuhanControllers.add(TextEditingController());
      _hargaDetailControllers.add(TextEditingController());
    }
  }

  @override
  void dispose() {
    _barangController.dispose();
    _hargaBarangController.dispose();
    _uangController.dispose();
    _kebutuhanController.dispose();
    for (var controller in _detailKebutuhanControllers) {
      controller.dispose();
    }
    for (var controller in _hargaDetailControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  // Fungsi untuk menambah input detail kebutuhan secara dinamis
  void _addDetailInput() {
    setState(() {
      _detailKebutuhanControllers.add(TextEditingController());
      _hargaDetailControllers.add(TextEditingController());
    });
  }

  // Fungsi untuk membuat target (saat ini hanya navigasi ke halaman hasil)
  void _createTarget() {
    // Di sini Anda dapat menambahkan logika untuk menyimpan data target
    // dan melakukan perhitungan sebelum menavigasi ke halaman hasil.
    Navigator.pushNamed(context, '/target_result');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Buat Terget', // Typo pada gambar: "Terget"
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF42A5F5), // Biru terang sesuai gambar
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Container(
          padding: const EdgeInsets.all(20.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15.0),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.5),
                spreadRadius: 3,
                blurRadius: 7,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Barang:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: _barangController,
                            decoration: InputDecoration(
                              hintText: 'Masukkan Nama Barang',
                              border: const OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(10.0)),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor: Colors.grey[200],
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _hargaBarangController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              CurrencyInputFormatter(),
                            ],
                            decoration: InputDecoration(
                              hintText: 'Harga:',
                              border: const OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(10.0)),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor: Colors.grey[200],
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Input field untuk uang dengan format Rupiah
              _buildInputField(
                'Uang:',
                'Masukkan Nominal',
                _uangController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  CurrencyInputFormatter(),
                ],
              ),
              _buildDropdownField(
                'Hari/Minggu:',
                'Pilih hari/minggu',
                ['Satu Minggu', 'Dua Minggu', 'Satu Bulan'], // Contoh pilihan
                _selectedDay,
                (String? newValue) {
                  setState(() {
                    _selectedDay = newValue;
                  });
                },
              ),
              _buildDropdownField(
                'Kebutuhan:',
                'Masukkan Kebutuhan',
                ['Makan dan Minum', 'Transportasi', 'Hiburan', 'Belanja', 'Lain-lain'],
                _selectedNecessity,
                (String? newValue) {
                  setState(() {
                    _selectedNecessity = newValue;
                  });
                },
              ),
              const SizedBox(height: 20),
              const Text(
                'Rincian:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),
              // Daftar input detail kebutuhan yang dinamis
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _detailKebutuhanControllers.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: _detailKebutuhanControllers[index],
                            decoration: InputDecoration(
                              hintText: 'Kebutuhan ${index + 1}',
                              border: const OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(10.0)),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor: Colors.grey[200],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _hargaDetailControllers[index],
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              CurrencyInputFormatter(),
                            ],
                            decoration: InputDecoration(
                              hintText: 'Harga:',
                              border: const OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(10.0)),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor: Colors.grey[200],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: ElevatedButton(
                  onPressed: _addDetailInput,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green, // Warna tombol hijau
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  ),
                  child: const Text(
                    'Tambah',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Center(
                child: ElevatedButton(
                  onPressed: _createTarget,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1976D2), // Warna tombol biru gelap
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.0),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                  ),
                  child: const Text(
                    'Buat',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget pembangun input field teks dengan parameter keyboardType dan inputFormatters
  Widget _buildInputField(String label, String hint, TextEditingController controller,
      {TextInputType keyboardType = TextInputType.text,
      List<TextInputFormatter>? inputFormatters}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            keyboardType: keyboardType, // Terapkan keyboardType
            inputFormatters: inputFormatters, // Terapkan inputFormatters
            decoration: InputDecoration(
              hintText: hint,
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(10.0)),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[200],
              contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  // Widget pembangun dropdown field
  Widget _buildDropdownField(
    String label,
    String hint,
    List<String> items,
    String? selectedValue,
    ValueChanged<String?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: selectedValue,
            hint: Text(hint),
            decoration: InputDecoration(
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(10.0)),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[200],
              contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            ),
            items: items.map((String item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(item),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

// Halaman Hasil Target
class TargetResultPage extends StatelessWidget {
  final String targetItem;
  final String targetPrice;
  final String totalMoney;
  final String numberOfDays;
  final String necessity;
  final List<Map<String, String>> details;
  final String remainingMoney;
  final String conclusion;

  const TargetResultPage({
    super.key,
    required this.targetItem,
    required this.targetPrice,
    required this.totalMoney,
    required this.numberOfDays,
    required this.necessity,
    required this.details,
    required this.remainingMoney,
    required this.conclusion,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Buat Terget', // Typo pada gambar: "Terget"
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF42A5F5), // Biru terang sesuai gambar
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Container(
          padding: const EdgeInsets.all(20.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15.0),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.5),
                spreadRadius: 3,
                blurRadius: 7,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  'Hasil',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                ),
              ),
              const Divider(height: 30, thickness: 1),
              _buildResultRow('Target Barang (Harga)', '$targetItem (Rp $targetPrice)'),
              _buildResultRow('Total Uang:', 'Rp $totalMoney'),
              _buildResultRow('Jumlah Hari:', numberOfDays),
              _buildResultRow('Kebutuhan:', necessity),
              const SizedBox(height: 10),
              const Text(
                'Rincian Kebutuhan (Dalam Satu Minggu):',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),
              // Menampilkan rincian kebutuhan
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: details.length,
                itemBuilder: (context, index) {
                  final entry = details[index].entries.first;
                  return _buildResultRow(entry.key, entry.value);
                },
              ),
              const Divider(height: 30, thickness: 1),
              _buildResultRow('Sisa Uang:', 'Rp $remainingMoney',
                  isBoldValue: true, valueColor: Colors.blue),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.yellow[100],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.yellow[700]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kesimpulan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      conclusion,
                      style: const TextStyle(
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildActionButton('Simpan', Colors.green, () {
                    // Aksi untuk tombol Simpan
                  }),
                  _buildActionButton('Edit', Colors.deepPurple, () {
                    Navigator.pop(context); // Kembali ke halaman edit
                  }),
                  _buildActionButton('Keluar', Colors.red, () {
                    Navigator.popUntil(context, ModalRoute.withName('/home')); // Kembali ke Home
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget pembangun baris hasil (label dan nilai)
  Widget _buildResultRow(String label, String value,
      {bool isBoldValue = false, Color valueColor = Colors.black87}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBoldValue ? FontWeight.bold : FontWeight.normal,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  // Widget pembangun tombol aksi (Simpan, Edit, Keluar)
  Widget _buildActionButton(String text, Color color, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 16),
      ),
    );
  }
}
