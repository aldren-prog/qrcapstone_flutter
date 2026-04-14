import 'package:flutter/material.dart';

import '../data/notification_store.dart';
import '../data/queue_history_store.dart';
import '../data/queue_store.dart';
import '../theme/app_colors.dart';
import 'queue_success_screen.dart';

class QueueCheckInScreen extends StatefulWidget {
  const QueueCheckInScreen({super.key});

  @override
  State<QueueCheckInScreen> createState() => _QueueCheckInScreenState();
}

class _QueueCheckInScreenState extends State<QueueCheckInScreen> {
  final _nameController = TextEditingController();
  String _selectedService = 'General Consultation';

  final _serviceTypes = const <String>[
    'General Consultation',
    'Dental Checkup',
    'Pediatrics',
    'Laboratory Test',
    'Vaccination',
  ];

  @override
  void dispose() {
    _nameController.dispose();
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
          'Queue Check-in',
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.priorityTint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.qr_code_scanner_rounded,
                      color: AppColors.primaryGreenDark,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'QR scanned successfully. Please confirm your details to join the queue.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textDark,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Full Name',
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: _fieldDecoration('Enter your full name'),
              ),
              const SizedBox(height: 18),
              Text(
                'Service Type',
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedService,
                items: _serviceTypes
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
                decoration: _fieldDecoration('Select service'),
                icon: const Icon(Icons.keyboard_arrow_down_rounded),
              ),
              const SizedBox(height: 26),
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: () {
                    final name = _nameController.text.trim();
                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter your full name.'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return;
                    }

                    final queueNumber = QueueStore.instance.issueQueueNumber();

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Prototype: Check-in submitted for $name ($_selectedService).',
                        ),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    NotificationStore.instance.add(
                      PatientNotification(
                        id: '${DateTime.now().millisecondsSinceEpoch}_checkin',
                        createdAt: DateTime.now(),
                        kind: PatientNotificationKind.queueCalled,
                        title: 'Queue check-in received',
                        body:
                            'You joined the queue for $_selectedService. Queue number: $queueNumber.',
                      ),
                    );
                    QueueHistoryStore.instance.addVisit(
                      QueueVisit(
                        id: '${DateTime.now().millisecondsSinceEpoch}_visit',
                        queueNumber: queueNumber,
                        name: name,
                        serviceType: _selectedService,
                        checkedInAt: DateTime.now(),
                      ),
                    );
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => QueueSuccessScreen(
                          name: name,
                          serviceType: _selectedService,
                          queueNumber: queueNumber,
                        ),
                      ),
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Submit Check-in',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.cardWhite,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
        borderSide: const BorderSide(color: AppColors.primaryGreen, width: 1.6),
      ),
    );
  }
}
