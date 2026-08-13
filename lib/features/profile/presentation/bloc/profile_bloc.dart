import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hypnotherapist_book_mitra/features/profile/data/model/therapist_model.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  ProfileBloc() : super(ProfileInitial()) {
    on<UpdateAvailability>((event, emit) async {
      emit(ProfileLoading());
      try {
        final user = _auth.currentUser;
        if (user == null) return;
        await _firestore.collection('therapists').doc(user.uid).update({
          'isAvailable': event.isAvailable,
        });
        add(LoadProfile());
      } catch (e) {
        emit(ProfileFailure(e.toString()));
      }
    });

    on<UpdateChatSettings>((event, emit) async {
      emit(ProfileLoading());
      try {
        final user = _auth.currentUser;
        if (user == null) return;

        await _firestore.collection('therapists').doc(user.uid).update({
          'chatPreference': event.preference,
        });
        add(LoadProfile());
      } catch (e) {
        emit(ProfileFailure(e.toString()));
      }
    });

    on<LoadProfile>((event, emit) async {
      emit(ProfileLoading());
      try {
        final user = _auth.currentUser;
        if (user == null) {
          emit(const ProfileFailure('Sesi berakhir, silakan login kembali.'));
          return;
        }
        final doc = await _firestore
            .collection('therapists')
            .doc(user.uid)
            .get();
        if (doc.exists) {
          final therapist = TherapistModel.fromFirestore(doc);

          if (therapist.photoUrl == null || therapist.photoUrl!.isEmpty) {
            if (user.photoURL != null && user.photoURL!.isNotEmpty) {
              await _firestore.collection('therapists').doc(user.uid).set({
                'photoUrl': user.photoURL,
              }, SetOptions(merge: true));
            }
          }

          emit(ProfileLoaded(therapist));
        } else {
          final newTherapist = TherapistModel(
            uid: user.uid,
            name: user.displayName ?? '',
            email: user.email ?? '',
            isProfileComplete: false,
          );
          await _firestore.collection('therapists').doc(user.uid).set({
            'name': user.displayName ?? '',
            'email': user.email ?? '',
            'photoUrl': user.photoURL ?? '',
            'isProfileComplete': false,
          }, SetOptions(merge: true));
          emit(ProfileLoaded(newTherapist));
        }
      } catch (e) {
        emit(ProfileFailure(e.toString()));
      }
    });

    on<UpdateProfile>((event, emit) async {
      emit(ProfileLoading());
      try {
        final user = _auth.currentUser;
        if (user == null) {
          emit(const ProfileFailure('Sesi berakhir, silakan login kembali.'));
          return;
        }

        // Profil dianggap lengkap begitu terapis mengisi data inti ini —
        // dari titik ini profilnya baru boleh muncul di daftar publik app klien.
        await _firestore.collection('therapists').doc(user.uid).set({
          'name': event.name,
          'phoneNumber': event.phoneNumber,
          'address': event.address,
          'specialization': event.specialization,
          'experience': event.experience,
          'practiceDays': event.practiceDays,
          'practiceHours': event.practiceHours,
          'description': event.description,
          'isProfileComplete': true,
        }, SetOptions(merge: true));
        emit(ProfileUpdateSuccess());
        add(LoadProfile());
      } catch (e) {
        emit(ProfileFailure(e.toString()));
      }
    });
  }
}
