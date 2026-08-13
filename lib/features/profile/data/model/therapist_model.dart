import 'package:cloud_firestore/cloud_firestore.dart';

class TherapistModel {
  final String uid;
  final String name;
  final String email;
  final String? phoneNumber;
  final String? address;
  final String? specialization;
  final int? experience;
  final String? photoUrl;
  final String? practiceDays;
  final String? practiceHours;
  final String? description;
  final String chatPreference;
  final bool? isAvailable;
  final bool isProfileComplete;


  TherapistModel({
    required this.uid,
    required this.name,
    required this.email,
    this.phoneNumber,
    this.address,
    this.specialization,
    this.experience,
    this.photoUrl,
    this.practiceDays,
    this.practiceHours,
    this.description,
    this.chatPreference = 'in_app',
    this.isAvailable,
    this.isProfileComplete = false,
  });

  factory TherapistModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TherapistModel(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phoneNumber: data['phoneNumber'],
      address: data['address'],
      specialization: data['specialization'],
      experience: data['experience'],
      photoUrl: data['photoUrl'],
      practiceDays: data['practiceDays'],
      practiceHours: data['practiceHours'],
      description: data['description'],
      chatPreference: data['chatPreference'] ?? 'in_app',
      isAvailable: data['isAvailable'] as bool?,
      isProfileComplete: data['isProfileComplete'] as bool? ?? false,
    );


  }
}