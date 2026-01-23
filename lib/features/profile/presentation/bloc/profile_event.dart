part of 'profile_bloc.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class LoadProfile extends ProfileEvent {}

class UpdateChatSettings extends ProfileEvent {
  final String preference;
  const UpdateChatSettings(this.preference);
}

class UpdateProfile extends ProfileEvent {
  final String name;
  final String? phoneNumber;
  final String? address;
  final String? specialization;
  final int? experience;
  final String? practiceDays;
  final String? practiceHours;
  final String? description;

  const UpdateProfile({
    required this.name,
    this.phoneNumber,
    this.address,
    this.specialization,
    this.practiceDays,
    this.practiceHours,
    this.experience,
    this.description,
  });

  @override
  List<Object?> get props => [
    name,
    phoneNumber,
    address,
    specialization,
    experience,
    practiceDays,
    practiceHours,
    description,
  ];
}

class UpdateAvailability extends ProfileEvent {
  final bool isAvailable;

  const UpdateAvailability(this.isAvailable);

  @override
  List<Object?> get props => [isAvailable];
}