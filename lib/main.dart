import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

void main(List<String> args) {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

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
  late PageController _pageController;
  late final AudioPlayer _audioPlayer;

  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  int _currentPage = 0;
  final List<String> _myPhotos = [
    'assets/our_photo.jpg',
    'assets/our_photo1.jpg',
    'assets/our_photo2.jpg',
  ];

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 2), () {
      FlutterNativeSplash.remove();
    });

    _audioPlayer = AudioPlayer();
    _audioPlayer.setReleaseMode(ReleaseMode.loop);

    _audioPlayer.setSource(AssetSource('rather_be.mp3'));

    // Listen perubahan durasi & posisi
    _audioPlayer.onDurationChanged.listen((d) => setState(() => _duration = d));
    _audioPlayer.onPositionChanged.listen((p) => setState(() => _position = p));
    _audioPlayer.onPlayerStateChanged.listen((state) {
      setState(() => _isPlaying = state == PlayerState.playing);
    });

    _pageController = PageController(initialPage: 0);
    Timer.periodic(Duration(seconds: 3), (Timer timer) {
      if (_currentPage < _myPhotos.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }

      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage,
          duration: Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
      }
    });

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
    _audioPlayer.dispose();
    super.dispose();
  }

  void _showMusicReason() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFFFDF7F2), // Warna cream biar senada
        title: Text(
          "Kenapa 'Rather Be'?",
          style: GoogleFonts.quicksand(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF5F7161),
          ),
          textAlign: TextAlign.center,
        ),
        content: Text(
          "Aku pilih lagu ini karena liriknya bilang 'As long as I'm with you, there's no place I'd rather be'.\n\n"
          "Sama kayak aku, mau sesibuk apapun aku ngoding atau serumit apapun 'bug' yang aku hadapi, "
          "asalkan ada kamu di samping aku, itu udah cukup banget. Kamu itu 'home' buat aku. ❤️",
          style: GoogleFonts.quicksand(fontSize: 15, height: 1.5),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Oalah, Sayang Banget! 🥰",
              style: TextStyle(color: Color(0xFF5F7161)),
            ),
          ),
        ],
      ),
    );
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

                SizedBox(
                  height: 220,
                  width: double.infinity,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _myPhotos.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(25),
                          image: DecorationImage(
                            image: AssetImage(_myPhotos[index]),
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
                      );
                    },
                  ),
                ),

                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_myPhotos.length, (index) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 8,
                      width: _currentPage == index
                          ? 20
                          : 8, // Titik yang aktif jadi panjang
                      decoration: BoxDecoration(
                        color: _currentPage == index
                            ? const Color(0xFF5F7161)
                            : Colors.grey,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    );
                  }),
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

                Container(
                  margin: EdgeInsets.symmetric(vertical: 20),
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Color(0xFF5F7161).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(
                              _isPlaying
                                  ? Icons.pause_circle_filled
                                  : Icons.play_circle_filled,
                            ),
                            iconSize: 50,
                            color: Color(0xFF5F7161),
                            onPressed: () async {
                              if (_isPlaying) {
                                await _audioPlayer.pause();
                              } else {
                                await _audioPlayer.resume();
                              }
                            },
                          ),
                          SizedBox(height: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Clean Bandit - Rather Be feat. Jess Glynne",
                                  style: GoogleFonts.quicksand(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: _showMusicReason,
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.info_outline,
                                        size: 14,
                                        color: Colors.grey,
                                      ),
                                      SizedBox(width: 5),
                                      Text(
                                        "Kenapa Lagu Ini?",
                                        style: GoogleFonts.quicksand(
                                          fontSize: 12,
                                          color: Colors.grey,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        min: 0,
                        max: _duration.inSeconds.toDouble() > 0
                            ? _duration.inSeconds.toDouble()
                            : 1.0,
                        value: _position.inSeconds.toDouble(),
                        activeColor: Color(0xFF5F7161),
                        onChanged: (value) async {
                          final position = Duration(seconds: value.toInt());
                          await _audioPlayer.seek(position);
                        },
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_formatDuration(_position)),
                            Text(_formatDuration(_duration)),
                          ],
                        ),
                      ),
                    ],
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

String _formatDuration(Duration duration) {
  String twoDigits(int n) => n.toString().padLeft(2, "0");
  final minutes = twoDigits(duration.inMinutes.remainder(60));
  final seconds = twoDigits(duration.inSeconds.remainder(60));
  return "$minutes:$seconds";
}
