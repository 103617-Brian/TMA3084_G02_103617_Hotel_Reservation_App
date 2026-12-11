import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'gemini_qa_page.dart';
import 'hotel_map_page.dart';
import 'services/hotel_service.dart';

import 'services/reservation_service.dart';
import 'room_type.dart';
import 'validators.dart';
import 'room_list_page.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({
    super.key,
    this.reservationWriter,
    this.userId,
    this.hotelRepository,
  });
  final ReservationWriter? reservationWriter;
  final String? userId;
  final HotelRepository? hotelRepository;

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  late final ReservationWriter _reservationWriter;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _reservationWriter = widget.reservationWriter ?? ReservationService();
  }

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkIn;
  double _guests = 2;
  RoomPreference _room = RoomPreference.double;
  bool _breakfast = false;
  bool _accepted = false;
  String? _dateError;
  String? _policyError;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submitReservation() async {
    final isFormValid = _formKey.currentState?.validate() ?? false;
    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);

    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });

    if (!isFormValid || dateError != null || policyError != null) {
      return;
    }

    final userId = widget.userId ?? FirebaseAuth.instance.currentUser?.uid;

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in before making a reservation.'),
        ),
      );
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() {
      _isSubmitting = true;
    });

    try {
      await _reservationWriter.createReservation(
        userId: userId,
        guestName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        checkInDate: _checkIn!,
        guests: _guests.round(),
        roomType: _room.name,
        breakfast: _breakfast,
        policyAccepted: _accepted,
      );

      if (!mounted) return;

      messenger.showSnackBar(
        const SnackBar(content: Text('Reservation saved successfully!')),
      );

      navigator.push(
        MaterialPageRoute(builder: (context) => const RoomListPage()),
      );
    } catch (_) {
      if (!mounted) return;

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Failed to save reservation. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hotel Reservation'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome),
            tooltip: 'Ask Gemini',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const GeminiQaPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.map),
            tooltip: 'View hotel map',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      HotelMapPage(hotelService: widget.hotelRepository),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Guest Details',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Guest name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: validateName,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                validator: validatePhone,
              ),
              const SizedBox(height: 20),

              const Text(
                'Check-in Date',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              OutlinedButton.icon(
                onPressed: () async {
                  final selectedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );

                  if (selectedDate != null) {
                    setState(() {
                      _checkIn = selectedDate;
                      _dateError = null;
                    });
                  }
                },
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  _checkIn == null
                      ? 'Choose check-in date'
                      : '${_checkIn!.day}/${_checkIn!.month}/${_checkIn!.year}',
                ),
              ),

              if (_dateError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _dateError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),

              const SizedBox(height: 24),

              const Text(
                'Number of Guests',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Slider(
                value: _guests,
                min: 1,
                max: 5,
                divisions: 4,
                label: _guests.round().toString(),
                onChanged: (value) {
                  setState(() {
                    _guests = value;
                  });
                },
              ),
              Text('Guests: ${_guests.round()}'),

              const SizedBox(height: 24),

              const Text(
                'Room Preference',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Wrap(
                spacing: 8,
                children: RoomPreference.values.map((room) {
                  return ChoiceChip(
                    label: Text(room.name),
                    selected: _room == room,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _room = room;
                        });
                      }
                    },
                  );
                }).toList(),
              ),

              SwitchListTile(
                title: const Text('Include breakfast'),
                value: _breakfast,
                onChanged: (value) {
                  setState(() {
                    _breakfast = value;
                  });
                },
              ),

              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('I accept the hotel policy'),
                value: _accepted,
                onChanged: (value) {
                  setState(() {
                    _accepted = value ?? false;
                    _policyError = null;
                  });
                },
              ),

              if (_policyError != null)
                Text(
                  _policyError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitReservation,
                  child: _isSubmitting
                      ? const CircularProgressIndicator()
                      : const Text('Reserve'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
