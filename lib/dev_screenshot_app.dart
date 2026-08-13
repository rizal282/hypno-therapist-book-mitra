import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/page/login_page.dart';
import 'features/orders/presentation/page/request_page.dart';
import 'features/orders/presentation/bloc/order_bloc.dart';
import 'features/orders/data/model/order_model.dart';
import 'features/orders/data/model/order_status.dart';
import 'features/orders/presentation/page/order_detail_page.dart';
import 'features/profile/data/model/therapist_model.dart';

// SCREENSHOT-ONLY harness for Play Store listing images.
// Not part of the shipped app entry point (main.dart). Renders the real
// screens with seeded dummy data instead of live Firestore reads, so no
// login is required to capture representative screenshots.

final dummyOrder1 = OrderModel(
  id: 'demo-order-1',
  username: 'Budi Santoso',
  complaint:
      'Sulit tidur (insomnia) sejak 2 minggu terakhir, ingin konsultasi jadwal sesi.',
  address: 'Jl. Merdeka No. 12, Bandung',
  scheduledTime: DateTime.now().add(const Duration(days: 2, hours: 3)),
  status: OrderStatus.pending,
);

final dummyOrder2 = OrderModel(
  id: 'demo-order-2',
  username: 'Siti Rahma',
  complaint: 'Kecemasan berlebih menjelang presentasi kerja.',
  address: 'Jl. Asia Afrika No. 5, Bandung',
  scheduledTime: DateTime.now().add(const Duration(days: 1, hours: 5)),
  status: OrderStatus.pending,
);

final dummyTherapistModel = TherapistModel(
  uid: 'demo-mitra-1',
  name: 'Dr. Anisa Putri, M.Psi',
  email: 'anisa.putri@example.com',
  phoneNumber: '0812-3456-7890',
  address: 'Jl. Merdeka No. 12, Bandung',
  specialization: 'Hipnoterapi Klinis',
  experience: 8,
  practiceDays: 'Senin - Jumat',
  practiceHours: '09:00 - 17:00',
  description:
      'Berpengalaman membantu klien mengatasi kecemasan, insomnia, dan '
      'kebiasaan merokok melalui pendekatan hipnoterapi klinis.',
  chatPreference: 'in_app',
  isAvailable: true,
);

// Extends the real OrderBloc (not just its base type) so BlocProvider<OrderBloc>
// typing still matches what the real screens expect, then overrides the
// emitted state immediately instead of dispatching Firestore-touching events.
class DummyOrderBloc extends OrderBloc {
  DummyOrderBloc(OrderState initial) {
    emit(initial);
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ScreenshotApp());
}

class ScreenshotApp extends StatelessWidget {
  const ScreenshotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HypnoBook Mitra Screenshots',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => BlocProvider(
              create: (_) => AuthBloc(),
              child: const LoginPage(),
            ),
        '/requests': (context) => BlocProvider<OrderBloc>(
              create: (_) => DummyOrderBloc(
                OrderLoaded(
                  requests: [dummyOrder1, dummyOrder2],
                  ongoing: [],
                  history: [],
                ),
              ),
              child: const RequestPage(),
            ),
        '/detail': (context) => BlocProvider<OrderBloc>(
              create: (_) => DummyOrderBloc(
                OrderLoaded(
                  requests: [dummyOrder1],
                  ongoing: [],
                  history: [],
                ),
              ),
              child: OrderDetailPage(order: dummyOrder1, isRequest: true),
            ),
        '/profile': (context) =>
            MitraProfilePreview(therapist: dummyTherapistModel),
      },
    );
  }
}

// Visual replica of ProfilePage's populated state. ProfilePage creates its
// own ProfileBloc internally and calls Firestore on load, so it can't be fed
// dummy data via an ancestor provider — this mirrors its layout instead.
class MitraProfilePreview extends StatelessWidget {
  final TherapistModel therapist;
  const MitraProfilePreview({super.key, required this.therapist});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Mitra')),
      body: ListView(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(therapist.name),
            accountEmail: Text(therapist.email),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 40, color: Colors.teal),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Deskripsi'),
            subtitle: Text(therapist.description ?? 'Belum diisi'),
          ),
          const ListTile(
            leading: Icon(Icons.edit_note),
            title: Text('Lengkapi Profil'),
            subtitle: Text('Lengkapi data diri Anda sebagai terapis'),
          ),
          const ListTile(
            leading: Icon(Icons.settings),
            title: Text('Pengaturan Chat'),
            subtitle: Text('In-App Chat'),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.event_available),
            title: const Text('Status Ketersediaan'),
            subtitle:
                const Text('Aktifkan jika Anda siap menerima pesanan baru.'),
            value: therapist.isAvailable ?? false,
            onChanged: (_) {},
          ),
          ListTile(
            leading: const Icon(Icons.calendar_month),
            title: const Text('Jadwal Praktek'),
            subtitle: Text(
                '${therapist.practiceDays ?? "-"}\n${therapist.practiceHours ?? "-"}'),
          ),
          const ListTile(
            leading: Icon(Icons.privacy_tip_outlined),
            title: Text('Kebijakan Privasi'),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Tentang Aplikasi'),
            subtitle: Text('Versi 1.0.0 (MVP)'),
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.delete_forever, color: Colors.red),
            title: Text('Hapus Akun', style: TextStyle(color: Colors.red)),
          ),
          const ListTile(
            leading: Icon(Icons.logout, color: Colors.red),
            title: Text('Keluar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
