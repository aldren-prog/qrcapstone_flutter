import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/appointment_store.dart';
import '../data/patient_profile_store.dart';
import '../firebase/firebase_bootstrap.dart';
import '../theme/app_colors.dart';
import 'appointment_confirmed_screen.dart';

class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({super.key});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final _noteController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  String _selectedDepartment = 'General Medicine';
  String _selectedService = 'Dental Checkup';
  String? _selectedDoctor;
  String? _selectedTime = '09:00 AM';

  final _departments = const <String>[
    'General Medicine',
    'Dental',
    'Pediatrics',
    'Laboratory',
  ];

  final _services = const <String>[
    'Dental Checkup',
    'General Consultation',
    'Pediatrics',
    'Laboratory Test',
    'Vaccination',
  ];

  final _times = const <String>[
    '09:00 AM',
    '10:30 AM',
    '11:45 AM',
    '01:15 PM',
    '02:30 PM',
    '04:00 PM',
  ];

  final Map<String, List<_DoctorOption>> _doctorDirectory = const {
    'General Medicine': [
      _DoctorOption('Dr. Maria Santos', true),
      _DoctorOption('Dr. Kevin Reyes', false),
      _DoctorOption('Dr. Angela Cruz', true),
    ],
    'Dental': [
      _DoctorOption('Dr. John Dela Paz', true),
      _DoctorOption('Dr. Sarah Lim', false),
      _DoctorOption('Dr. Carlo Bautista', true),
    ],
    'Pediatrics': [
      _DoctorOption('Dr. Bea Ramirez', true),
      _DoctorOption('Dr. Noel Torres', true),
      _DoctorOption('Dr. Ira Molina', false),
    ],
    'Laboratory': [
      _DoctorOption('Dr. Paolo David', false),
      _DoctorOption('Dr. Hannah Lee', true),
      _DoctorOption('Dr. Carlo Mendez', true),
    ],
  };

  List<_DoctorOption> get _doctorsForDepartment =>
      _doctorDirectory[_selectedDepartment] ?? const <_DoctorOption>[];

  void _syncDoctorSelection() {
    final doctors = _doctorsForDepartment;
    if (doctors.isEmpty) {
      _selectedDoctor = null;
      return;
    }
    final stillExists = doctors.any(
      (d) => d.name == _selectedDoctor && d.available,
    );
    if (!stillExists) {
      String? firstAvailable;
      for (final d in doctors) {
        if (d.available) {
          firstAvailable = d.name;
          break;
        }
      }
      _selectedDoctor = firstAvailable;
    }
  }

  @override
  void initState() {
    super.initState();
    _syncDoctorSelection();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.mintBackground,
      appBar: AppBar(
        backgroundColor: AppColors.mintBackground,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          color: AppColors.textDark,
        ),
        centerTitle: true,
        title: Text(
          'Book Appointment',
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _CalendarCard(
                        selectedDate: _selectedDate,
                        onChanged: (d) => setState(() => _selectedDate = d),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Select Service',
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedService,
                        items: _services
                            .map(
                              (s) => DropdownMenuItem<String>(
                                value: s,
                                child: Text(s),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v == null) return;
                          setState(() => _selectedService = v);
                        },
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AppColors.cardWhite,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.primaryGreen,
                              width: 1.6,
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Department',
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedDepartment,
                        items: _departments
                            .map(
                              (d) => DropdownMenuItem<String>(
                                value: d,
                                child: Text(d),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v == null) return;
                          setState(() {
                            _selectedDepartment = v;
                            _syncDoctorSelection();
                          });
                        },
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AppColors.cardWhite,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.primaryGreen,
                              width: 1.6,
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Doctor Availability',
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _doctorsForDepartment.map((doc) {
                          final selected =
                              _selectedDoctor == doc.name && doc.available;
                          return _DoctorChip(
                            name: doc.name,
                            available: doc.available,
                            selected: selected,
                            onTap: () {
                              if (!doc.available) return;
                              setState(() => _selectedDoctor = doc.name);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Available Time',
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _times.map((t) {
                          final selected = _selectedTime == t;
                          final disabled = t == '04:00 PM';
                          return _TimeChip(
                            label: t,
                            selected: selected,
                            disabled: disabled,
                            onTap: () {
                              if (disabled) return;
                              setState(() => _selectedTime = t);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Additional Note (Optional)',
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _noteController,
                        maxLines: 5,
                        maxLength: 500,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText:
                              'Mention any symptoms or specific requests...',
                          filled: true,
                          fillColor: AppColors.cardWhite,
                          alignLabelWithHint: true,
                          contentPadding: const EdgeInsets.fromLTRB(
                            14,
                            14,
                            14,
                            12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.primaryGreen,
                              width: 1.6,
                            ),
                          ),
                          suffixIcon: Padding(
                            padding: const EdgeInsets.only(bottom: 6, right: 6),
                            child: Align(
                              alignment: Alignment.bottomRight,
                              widthFactor: 1,
                              heightFactor: 1,
                              child: Icon(
                                Icons.drag_handle_rounded,
                                color: Colors.grey.shade400,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 54,
                child: FilledButton(
                  onPressed: () {
                    final note = _noteController.text.trim();
                    if (_selectedTime == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Prototype: Pick a time first.'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return;
                    }
                    if (_selectedDoctor == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please choose an available doctor.'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return;
                    }

                    final user = FirebaseAuth.instance.currentUser;
                    if (user == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please log in to book an appointment.'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return;
                    }

                    final profile = PatientProfileStore.instance.profile;
                    final patientName = profile.fullName.trim().isNotEmpty
                        ? profile.fullName.trim()
                        : (user.displayName ?? 'Patient');
                    final patientEmail =
                        user.email ?? profile.email.trim();

                    final id = FirebaseBootstrap.isReady
                        ? FirebaseFirestore.instance
                            .collection('appointments')
                            .doc()
                            .id
                        : '${DateTime.now().millisecondsSinceEpoch}_${_selectedService.hashCode}';

                    AppointmentStore.instance.addAppointment(
                      SavedAppointment(
                        id: id,
                        createdAt: DateTime.now(),
                        service: _selectedService,
                        department: _selectedDepartment,
                        doctor: _selectedDoctor!,
                        date: _selectedDate,
                        time: _selectedTime!,
                        note: note,
                        verified: false,
                        patientUid: user.uid,
                        patientName: patientName,
                        patientEmail: patientEmail,
                      ),
                    );

                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => AppointmentConfirmedScreen(
                          service: _selectedService,
                          department: _selectedDepartment,
                          doctor: _selectedDoctor!,
                          date: _selectedDate,
                          time: _selectedTime!,
                          additionalNote: note,
                        ),
                      ),
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Confirm Booking',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarCard extends StatelessWidget {
  const _CalendarCard({
    required this.selectedDate,
    required this.onChanged,
  });

  final DateTime selectedDate;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final firstDate = DateTime(now.year - 1);
    final lastDate = DateTime(now.year + 2);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: AppColors.primaryGreen,
                onPrimary: Colors.white,
              ),
        ),
        child: CalendarDatePicker(
          initialDate: selectedDate,
          firstDate: firstDate,
          lastDate: lastDate,
          onDateChanged: onChanged,
        ),
      ),
    );
  }
}

class _TimeChip extends StatelessWidget {
  const _TimeChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.disabled = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final borderColor = disabled
        ? Colors.grey.shade200
        : (selected ? AppColors.primaryGreen : Colors.grey.shade300);
    final bg = disabled
        ? Colors.grey.shade50
        : (selected ? AppColors.priorityTint : AppColors.cardWhite);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: borderColor,
              width: selected && !disabled ? 2 : 1,
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: disabled ? Colors.grey.shade400 : AppColors.textDark,
                ),
          ),
        ),
      ),
    );
  }
}

class _DoctorOption {
  const _DoctorOption(this.name, this.available);

  final String name;
  final bool available;
}

class _DoctorChip extends StatelessWidget {
  const _DoctorChip({
    required this.name,
    required this.available,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final bool available;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = !available
        ? Colors.grey.shade300
        : (selected ? AppColors.primaryGreen : Colors.grey.shade300);
    final bg = !available
        ? Colors.grey.shade100
        : (selected ? AppColors.priorityTint : AppColors.cardWhite);
    final textColor = !available ? Colors.grey.shade500 : AppColors.textDark;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: available ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: borderColor,
              width: selected && available ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                available ? Icons.person_rounded : Icons.person_off_rounded,
                size: 16,
                color: available
                    ? AppColors.primaryGreenDark
                    : Colors.grey.shade500,
              ),
              const SizedBox(width: 6),
              Text(
                name,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(width: 8),
              Text(
                available ? 'Available' : 'Unavailable',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: available
                          ? AppColors.primaryGreenDark
                          : Colors.grey.shade500,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

