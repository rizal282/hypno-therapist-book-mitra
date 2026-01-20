

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hypnotherapist_book_mitra/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:hypnotherapist_book_mitra/features/auth/presentation/page/login_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil Mitra')),
      body: ListView(
        children: [
          UserAccountsDrawerHeader(
            accountName: const Text("Mitra Terapis"),
            accountEmail: Text(user?.email ?? "guest@mitra.com"),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 40, color: Colors.teal),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Tentang Aplikasi'),
            subtitle: const Text('Versi 1.0.0 (MVP)'),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Hypnotherapist Mitra',
                applicationVersion: '1.0.0',
                applicationLegalese: '© 2024 HypnoApp',
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Kebijakan Privasi'),
            onTap: () {
              // Navigasi ke halaman webview atau dialog kebijakan privasi
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Keluar', style: TextStyle(color: Colors.red)),
            onTap: () {
              context.read<AuthBloc>().add(LogoutRequested());
            },
          ),
        ],
      ),
    );
  }
}