import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hypnotherapist_book_mitra/features/home/presentation/page/chat_list_page.dart';
import 'package:hypnotherapist_book_mitra/features/orders/presentation/page/history_page.dart';
import 'package:hypnotherapist_book_mitra/features/orders/presentation/page/request_page.dart';
import 'package:hypnotherapist_book_mitra/features/profile/presentation/page/profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  late Stream<QuerySnapshot> _unreadChatStream;

  final List<Widget> _pages = [
    const RequestPage(),
    const ChatListPage(),
    const HistoryPage(),
    const ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    _unreadChatStream = FirebaseFirestore.instance
        .collectionGroup('messages')
        .where('isRead', isEqualTo: false)
        .where('senderId', isNotEqualTo: FirebaseAuth.instance.currentUser?.uid)
        .snapshots();

    WidgetsBinding.instance.addPostFrameCallback((_) => _checkProfileCompleteness());
  }

  Future<void> _checkProfileCompleteness() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('therapists')
        .doc(user.uid)
        .get();

    final isProfileComplete = doc.data()?['isProfileComplete'] == true;
    if (isProfileComplete || !mounted) return;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.info_outline, color: Colors.amber, size: 32),
        title: const Text('Lengkapi Profil Anda'),
        content: const Text(
          'Profil Anda belum lengkap, sehingga belum tampil di daftar terapis '
          'yang dilihat klien di HypnoBook. Lengkapi profil sekarang agar klien '
          'bisa menemukan dan membooking Anda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Nanti'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              setState(() {
                _currentIndex = 3;
              });
            },
            child: const Text('Lengkapi Sekarang'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_active),
            label: 'Permintaan',
          ),
          BottomNavigationBarItem(
            icon: StreamBuilder<QuerySnapshot>(
              stream: _unreadChatStream,
              builder: (context, snapshot) {
                int count = 0;
                if (snapshot.hasData) {
                  count = snapshot.data!.docs.length;
                }
                return Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.chat),
                );
              },
            ),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}