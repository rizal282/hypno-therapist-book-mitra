import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hypnotherapist_book_mitra/features/profile/data/model/therapist_model.dart';
import 'package:hypnotherapist_book_mitra/features/profile/presentation/bloc/profile_bloc.dart';

class EditProfilePage extends StatefulWidget {
  final TherapistModel therapist;

  const EditProfilePage({super.key, required this.therapist});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _specializationController;
  late final TextEditingController _experienceController;
  late final TextEditingController _descriptionController;

  final List<String> _allDays = const ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
  final List<String> _selectedDays = [];

  TimeOfDay? _practiceStartTime;
  TimeOfDay? _practiceEndTime;

  @override
  void initState() {
    super.initState();
    _initControllers();
    _initPracticeData();
  }

  void _initControllers() {
    _nameController = TextEditingController(text: widget.therapist.name);
    _phoneController = TextEditingController(text: widget.therapist.phoneNumber);
    _addressController = TextEditingController(text: widget.therapist.address);
    _specializationController = TextEditingController(text: widget.therapist.specialization);
    _experienceController = TextEditingController(text: widget.therapist.experience?.toString());
    _descriptionController = TextEditingController(text: widget.therapist.description);
  }

  void _initPracticeData() {
    if (widget.therapist.practiceDays != null && widget.therapist.practiceDays!.isNotEmpty) {
      _selectedDays.addAll(widget.therapist.practiceDays!.split(',').map((e) => e.trim()));
    }

    if (widget.therapist.practiceHours != null && widget.therapist.practiceHours!.contains(' - ')) {
      final parts = widget.therapist.practiceHours!.split(' - ');
      if (parts.length == 2) {
        try {
          final startTimeParts = parts[0].split(':');
          final endTimeParts = parts[1].split(':');
          _practiceStartTime = TimeOfDay(hour: int.parse(startTimeParts[0]), minute: int.parse(startTimeParts[1]));
          _practiceEndTime = TimeOfDay(hour: int.parse(endTimeParts[0]), minute: int.parse(endTimeParts[1]));
        } catch (e) {
          _practiceStartTime = null;
          _practiceEndTime = null;
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _specializationController.dispose();
    _experienceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final practiceHours = _formatPracticeHours();

      context.read<ProfileBloc>().add(
            UpdateProfile(
              name: _nameController.text,
              phoneNumber: _phoneController.text,
              address: _addressController.text,
              specialization: _specializationController.text,
              experience: int.tryParse(_experienceController.text),
              practiceDays: _selectedDays.join(', '),
              practiceHours: practiceHours,
              description: _descriptionController.text,
            ),
          );
    }
  }

  String _formatPracticeHours() {
    if (_practiceStartTime != null && _practiceEndTime != null) {
      final start = '${_practiceStartTime!.hour.toString().padLeft(2, '0')}:${_practiceStartTime!.minute.toString().padLeft(2, '0')}';
      final end = '${_practiceEndTime!.hour.toString().padLeft(2, '0')}:${_practiceEndTime!.minute.toString().padLeft(2, '0')}';
      return '$start - $end';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lengkapi Profil'),
      ),
      body: SafeArea(
        child: BlocConsumer<ProfileBloc, ProfileState>(
          listener: (context, state) {
            if (state is ProfileUpdateSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Profil berhasil diperbarui')),
              );
              Navigator.of(context).pop();
            }
            if (state is ProfileFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Gagal memperbarui: ${state.message}')),
              );
            }
          },
          builder: (context, state) {
            return Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  _buildTextField(
                    controller: _nameController,
                    label: 'Nama Lengkap',
                    validator: (value) => value!.isEmpty ? 'Nama tidak boleh kosong' : null,
                  ),
                  _buildTextField(
                    controller: _phoneController,
                    label: 'Nomor Telepon',
                    keyboardType: TextInputType.phone,
                  ),
                  _buildTextField(
                    controller: _addressController,
                    label: 'Alamat',
                    maxLines: 3,
                  ),
                  _buildTextField(
                    controller: _descriptionController,
                    label: 'Deskripsi Diri',
                    maxLines: 5,
                  ),
                  _buildTextField(
                    controller: _specializationController,
                    label: 'Spesialisasi (Cth: Hipnoterapi Klinis)',
                  ),
                  _buildTextField(
                    controller: _experienceController,
                    label: 'Pengalaman (Tahun)',
                    keyboardType: TextInputType.number,
                  ),
                  const Text('Hari Praktek', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  _buildDaySelector(),
                  const SizedBox(height: 16),
                  const Text('Jam Praktek', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  _buildTimeSelector(context),
                  const SizedBox(height: 32),
                  if (state is ProfileLoading)
                    const Center(child: CircularProgressIndicator())
                  else
                    ElevatedButton(
                      onPressed: _submit,
                      child: const Text('Simpan Perubahan'),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: validator,
        keyboardType: keyboardType,
        maxLines: maxLines,
      ),
    );
  }

  Widget _buildDaySelector() {
    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      children: _allDays.map((day) {
        return FilterChip(
          label: Text(day),
          selected: _selectedDays.contains(day),
          onSelected: (selected) {
            setState(() {
              if (selected) {
                _selectedDays.add(day);
              } else {
                _selectedDays.remove(day);
              }
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildTimeSelector(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _buildTimePickerField(context, 'Mulai', _practiceStartTime, (t) => setState(() => _practiceStartTime = t))),
        const SizedBox(width: 16),
        Expanded(child: _buildTimePickerField(context, 'Selesai', _practiceEndTime, (t) => setState(() => _practiceEndTime = t))),
      ],
    );
  }

  Widget _buildTimePickerField(BuildContext context, String label, TimeOfDay? time, Function(TimeOfDay) onTimePicked) {
    return InkWell(
      onTap: () async {
        final picked = await showTimePicker(context: context, initialTime: time ?? const TimeOfDay(hour: 9, minute: 0));
        if (picked != null) {
          onTimePicked(picked);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        child: Text(time?.format(context) ?? 'Pilih jam'),
      ),
    );
  }
}