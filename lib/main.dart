import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'pages/add_entry_page.dart';
import 'pages/gallery_page.dart';
import 'pages/motivation_page.dart';

void main() {
  runApp(const PersonalJournalApp());
}

class PersonalJournalApp extends StatelessWidget {
  const PersonalJournalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Personal Journal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        textTheme: const TextTheme(bodyMedium: TextStyle(fontSize: 16)),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final List<Widget> _pages = const [
    HomePage(),
    Center(child: Text('Tab Tambah (atau tekan tombol +)')),
    GalleryPage(),
    MotivationPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Background dengan gradasi lembut dan pola bayangan
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.fromARGB(255, 177, 251, 237),
                  Color(0xFFEAFBF9),
                  Color.fromARGB(255, 161, 255, 231),
                  Color.fromARGB(255, 186, 237, 255),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Tambahan dekorasi transparan di background agar tidak polos
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.teal.withOpacity(0.1),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.book_rounded,
                        size: 28,
                        color: Colors.teal,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Personal Journal',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Colors.teal,
                          ),
                        ),
                      ),
                      PopupMenuButton(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'about',
                            child: Text('Tentang Aplikasi'),
                          ),
                        ],
                        onSelected: (v) {
                          if (v == 'about') {
                            showAboutDialog(
                              context: context,
                              applicationName: 'Personal Journal',
                              applicationVersion: '1.0',
                              children: const [
                                Text(
                                  'Aplikasi catatan harian sederhana yang dapat menyimpan kegiatan, foto, dan waktu pelaksanaannya.',
                                ),
                              ],
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
                // area isi halaman
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _pages[_index],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      // Tombol tambah catatan
      floatingActionButton: _index == 0
          ? FloatingActionButton(
              backgroundColor: Colors.teal,
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddEntryPage()),
                );
                setState(() => _index = 0);
              },
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,

      // Bottom navigation
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) async {
            if (i == 1) {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddEntryPage()),
              );
              setState(() => _index = 0);
              return;
            }
            setState(() => _index = i);
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.teal,
          unselectedItemColor: Colors.grey[600],
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_outline),
              label: 'Tambah',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.photo_library),
              label: 'Galeri',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.lightbulb_outline),
              label: 'Motivasi',
            ),
          ],
        ),
      ),
    );
  }
}
