import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hypnotherapist_book_mitra/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:hypnotherapist_book_mitra/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:hypnotherapist_book_mitra/features/profile/presentation/page/edit_profile_page.dart';
import 'package:hypnotherapist_book_mitra/features/profile/presentation/page/privacy_policy_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  void _showChatSettingsDialog(BuildContext context, String currentPreference) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Pilih Metode Chat'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(
                title: const Text('WhatsApp (Redirect)'),
                subtitle: const Text('Membuka WhatsApp langsung ke nomor klien'),
                value: 'whatsapp',
                groupValue: currentPreference,
                onChanged: (value) {
                  context.read<ProfileBloc>().add(UpdateChatSettings(value!));
                  Navigator.pop(dialogContext);
                },
              ),
              RadioListTile<String>(
                title: const Text('In-App Chat'),
                subtitle: const Text('Chat menggunakan fitur dalam aplikasi'),
                value: 'in_app',
                groupValue: currentPreference,
                onChanged: (value) {
                  context.read<ProfileBloc>().add(UpdateChatSettings(value!));
                  Navigator.pop(dialogContext);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProfileBloc()..add(LoadProfile()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Profil Mitra')),
        body: BlocBuilder<ProfileBloc, ProfileState>(
          builder: (context, state) {
            if (state is ProfileInitial ||
                (state is ProfileLoading && state is! ProfileLoaded)) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is ProfileFailure) {
              return Center(
                  child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Gagal memuat profil: ${state.message}'),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<ProfileBloc>().add(LoadProfile()),
                    child: const Text('Coba Lagi'),
                  )
                ],
              ));
            }
            if (state is ProfileLoaded) {
              final therapist = state.therapist;
              return ListView(
                children: [
                  UserAccountsDrawerHeader(
                    accountName: Text(therapist.name.isNotEmpty
                        ? therapist.name
                        : "Mitra Terapis"),
                    accountEmail: Text(therapist.email),
                    currentAccountPicture: CircleAvatar(
                      backgroundColor: Colors.white,
                      backgroundImage: (therapist.photoUrl != null &&
                              therapist.photoUrl!.isNotEmpty)
                          ? NetworkImage(therapist.photoUrl!)
                          : null,
                      child: (therapist.photoUrl == null ||
                              therapist.photoUrl!.isEmpty)
                          ? const Icon(Icons.person,
                              size: 40, color: Colors.teal)
                          : null,
                    ),
                  ),
                  if (!therapist.isProfileComplete)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.amber.shade200),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline, color: Colors.amber.shade800, size: 20),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Profil Anda belum lengkap, sehingga belum tampil di daftar '
                              'terapis yang dilihat klien. Lengkapi profil Anda di bawah ini.',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: const Text('Deskripsi'),
                    subtitle: Text(therapist.description ?? 'Belum diisi'),
                    isThreeLine: therapist.description != null && therapist.description!.length > 50,
                  ),
                  ListTile(
                    leading: const Icon(Icons.edit_note),
                    title: const Text('Lengkapi Profil'),
                    subtitle:
                        const Text('Lengkapi data diri Anda sebagai terapis'),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BlocProvider.value(
                            value: BlocProvider.of<ProfileBloc>(context),
                            child: EditProfilePage(therapist: therapist),
                          ),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.settings),
                    title: const Text('Pengaturan Chat'),
                    subtitle: Text(therapist.chatPreference == 'whatsapp' ? 'WhatsApp (Redirect)' : 'In-App Chat'),
                    onTap: () {
                      _showChatSettingsDialog(context, therapist.chatPreference);
                    },
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.event_available),
                    title: const Text('Status Ketersediaan'),
                    subtitle: const Text('Aktifkan jika Anda siap menerima pesanan baru.'),
                    value: therapist.isAvailable ?? false,
                    onChanged: (value) {
                      // Baris ini mengasumsikan Anda memiliki event `UpdateAvailability` di ProfileBloc
                      // dan field `isAvailable` (boolean) di TherapistModel Anda.
                      context.read<ProfileBloc>().add(UpdateAvailability(value));
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.calendar_month),
                    title: const Text('Jadwal Praktek'),
                    subtitle: Text(
                        '${therapist.practiceDays ?? "-"}\n${therapist.practiceHours ?? "-"}'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text('Kebijakan Privasi'),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PrivacyPolicyPage(),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('Tentang Aplikasi'),
                    subtitle: const Text('Versi 1.0.0 (MVP)'),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('HypnoBook Mitra'),
                          content: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Versi 1.0.0',
                                  style: TextStyle(color: Colors.grey),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  '© 2024 HypnoApp',
                                  style: TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Aplikasi ini hanya untuk mengelola booking dan konsultasi jadwal '
                                  'dengan klien. Tidak digunakan untuk memberikan diagnosis medis, '
                                  'resep obat, maupun layanan penyembuhan/pengobatan apa pun.',
                                ),
                              ],
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Tutup'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.delete_forever, color: Colors.red),
                    title: const Text('Hapus Akun', style: TextStyle(color: Colors.red)),
                    onTap: () => _confirmDeleteAccount(context),
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: const Text('Keluar', style: TextStyle(color: Colors.red)),
                    onTap: () => context.read<AuthBloc>().add(LogoutRequested()),
                  ),
                ],
              );
            }
            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Akun'),
        content: const Text(
          'Akun dan data profil terapis Anda akan dihapus secara permanen dan tidak dapat '
          'dikembalikan. Riwayat pesanan yang pernah ditangani dapat tetap disimpan untuk '
          'kebutuhan administrasi, tapi tidak lagi terhubung dengan akun Anda.\n\n'
          'Lanjutkan hapus akun?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('therapists')
            .doc(user.uid)
            .delete();
        await user.delete();
      }
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        context.read<AuthBloc>().add(LogoutRequested());
      }
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      if (e.code == 'requires-recent-login') {
        await FirebaseAuth.instance.signOut();
        if (context.mounted) {
          context.read<AuthBloc>().add(LogoutRequested());
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Untuk keamanan, silakan masuk ulang lalu coba hapus akun kembali.',
              ),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus akun: ${e.message}')),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus akun: $e')));
    }
  }
}