import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hypnotherapist_book_mitra/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:hypnotherapist_book_mitra/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:hypnotherapist_book_mitra/features/profile/presentation/page/edit_profile_page.dart';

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
                  const Divider(),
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
}