import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main(List<String> args) {
  runApp(UcapanApp());
}

class UcapanApp extends StatelessWidget {
  const UcapanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: BerandaUcapan(),
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        textTheme: GoogleFonts.quicksandTextTheme(Theme.of(context).textTheme),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFC1D0B5),
          surface: const Color(0xFFFDF7F2),
        ),
      ),
    );
  }
}

String getGreeting() {
  var hour = DateTime.now().hour;
  if (hour < 12) return 'Selamat Pagi, Cantik';
  if (hour < 17) return 'Selamat Siang, Sayang';
  return 'Selamat Malam, Sayang';
}

class BerandaUcapan extends StatefulWidget {
  const BerandaUcapan({super.key});

  @override
  State<BerandaUcapan> createState() => _BerandaUcapanState();
}

class _BerandaUcapanState extends State<BerandaUcapan>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Inisialisasi Controller (Durasi 1.5 detik biar dramatis)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // 2. Logic Slide (Dari bawah ke posisi normal)
    _slideAnimation =
        Tween<Offset>(
          begin: const Offset(0, 0.3), // Mulai dari agak bawah
          end: Offset.zero, // Berhenti di posisi asli
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeOutBack, // Efek membal dikit biar asik
          ),
        );

    // 3. Logic Fade In (Dari transparan ke muncul)
    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    // Jalankan animasinya!
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80,
        title: Column(
          children: [
            Text(
              getGreeting(),
              style: TextStyle(fontSize: 15, color: Colors.grey),
            ),
            Text(
              "Minal Aidin Wal Faizin",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
        backgroundColor: Color(0xFFC1D0B5).withValues(alpha: 0.5),
      ),
      body: FadeTransition(
        opacity: _opacityAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                SizedBox(height: 20),

                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    image: const DecorationImage(
                      image: AssetImage('assets/our_photo.jpg'),
                      fit: BoxFit.cover,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 30),

                Text(
                  "Surat Maaf & Sayang",
                  style: GoogleFonts.sacramento(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF5F7161),
                  ),
                ),

                SizedBox(height: 20),

                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "Ayang... Selamat Lebaran ya!\n\n"
                    "Maafin aku kalau selama ini sering bikin kamu kesel, entah itu gara-gara aku telat bales chat karena keasyikan ngoding, atau gara-gara aku yang suka 'random' gak jelas.\n\n"
                    "Di hari yang fitri ini, aku mau bilang kalau kamu itu ibarat 'plot film' di hidup aku. Tanpa kamu, hidup aku cuma kumpulan 'Bug' yang nggak kelar-kelar. Makasih udah selalu jadi 'penyemangat' terbaik buat suasana hatiku.\n\n"
                    "Semoga lebaran depan kita udah nggak cuma kirim-kiriman aplikasi gini, tapi udah ngerayain bareng sambil mikirin masa depan. Love you more than my code! ❤️",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.quicksand(
                      fontSize: 16,
                      height: 1.6,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                ),

                SizedBox(height: 30),

                ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Ciee... aku juga kangen banget! 🥰"),
                        backgroundColor: Color(0xFF5F7161),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFC1D0B5),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                  ),
                  icon: Icon(Icons.favorite),
                  label: Text("Klik kalo kangen"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
