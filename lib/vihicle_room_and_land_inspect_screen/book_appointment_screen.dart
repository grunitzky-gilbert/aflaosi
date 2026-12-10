import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:get/get.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/theme/palette.dart';
import 'package:aflaosi/vihicle_room_and_land_inspect_screen/bookPayScreen.dart';
import 'package:aflaosi/Widgets/cartAnnes.dart';
import 'package:aflaosi/Widgets/custom_snackbar.dart';
import 'package:aflaosi/Widgets/loading_view.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class BookAppointment extends StatefulWidget {
  final user_model userw;
  final Map<String, dynamic> item;
  final String product_key;

  const BookAppointment({
    super.key,
    required this.userw,
    required this.item,
    required this.product_key,
  });

  @override
  State<BookAppointment> createState() => _BookAppointmentState();
}

class _BookAppointmentState extends State<BookAppointment> {
  // 1. SETTINGS & KEY
  final String googleApiKey = "AIzaSyCPJFvlfjMjSOCFsRDWQoLfvNBYUuQVgUo";
  final _formKey = GlobalKey<FormState>();

  // 2. CONTROLLERS
  final TextEditingController contactpersonName = TextEditingController();
  final TextEditingController contactpersonPhonenumber =
      TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController timeController = TextEditingController();
  final TextEditingController meetUpLocation = TextEditingController();

  // 3. TRACKING DATA
  LatLng? selectedMeetupLatLng;
  Map<String, dynamic> merchant = {};
  final call_api callCenter = call_api();

  String _generateUniqueCode() =>
      const Uuid().v4().toString().substring(0, 5).toUpperCase();

  @override
  void initState() {
    super.initState();
    tz_data
        .initializeTimeZones(); // Optimized: Pre-loaded timezone data into device memory once
    getBusiness(widget.item['merchant_uid']);
  }

  @override
  void dispose() {
    contactpersonName.dispose();
    contactpersonPhonenumber.dispose();
    dateController.dispose();
    timeController.dispose();
    meetUpLocation.dispose();
    super.dispose();
  }

  // --- REUSABLE DATA HELPERS ---

  // Dynamic Pricing Tier Engine (+GHS 50 Added Accross the Board)
  double get _getBookingFee {
    switch (widget.product_key) {
      case 'room':
        return 150.00;
      case 'vehicle':
        return 350.00;
      case 'land':
        return 550.00;
      default:
        return 350.00; // Safe default fallback
    }
  }

  String _getItemName() {
    switch (widget.product_key) {
      case 'vehicle':
        return "${widget.item['brand'] ?? ''} ${widget.item['model'] ?? ''}";
      case 'land':
        return "${widget.item['land_location'] ?? ''} ${widget.item['land_size'] ?? ''}";
      case 'room':
        return "${widget.item['roomType'] ?? ''} ${widget.item['room_location'] ?? ''}";
      default:
        return "Item";
    }
  }

  double _getItemPrice() {
    if (widget.product_key == 'land') {
      return (widget.item['landPrice'] ?? 0.0).toDouble();
    }
    return (widget.item['product_price'] ?? 0.0).toDouble();
  }

  // --- API BACKEND INTEGRATIONS ---

  getBusiness(String merchantUid) async {
    Map<String, dynamic> value =
        await callCenter.getBusiness_with_id(merchantUid);
    if (value['message'] == 'Data retrieved' && value['data'] != null) {
      setState(() {
        merchant.addAll(value['data']);
      });
    }
  }

  Future<List<dynamic>> _getLocationSuggestions(String query) async {
    if (query.length < 3) return [];
    final url =
        "https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$query&key=$googleApiKey&components=country:gh";
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      return json.decode(response.body)['predictions'];
    }
    return [];
  }

  Future<void> _getPlaceDetails(String placeId) async {
    final url =
        "https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=$googleApiKey";
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final loc = data['result']['geometry']['location'];
      setState(() {
        selectedMeetupLatLng = LatLng(loc['lat'], loc['lng']);
      });
    }
  }

  Future<void> _scheduleAppointmentAlarm(DateTime scheduledTime) async {
    FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
        FlutterLocalNotificationsPlugin();

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'inspection_alarm_id',
      'Inspection Reminders',
      channelDescription: 'Reminders for your scheduled item inspections',
      importance: Importance.max,
      priority: Priority.high,
      sound: const RawResourceAndroidNotificationSound('notification_sound'),
    );

    final NotificationDetails platformDetails =
        NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id: UniqueKey().hashCode,
      title: 'Inspection Today!',
      body:
          'Your inspection for ${_getItemName()} is scheduled for today at ${timeController.text}.',
      scheduledDate: tz.TZDateTime.from(scheduledTime, tz.local),
      notificationDetails: platformDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  // --- SUBMISSION ACTION HANDLER ---

  void _handleBookingSubmit() async {
    if (!_formKey.currentState!.validate() || selectedMeetupLatLng == null) {
      customSnackBar(
          "Location Required",
          "Please select a valid location from the dropdown suggestions",
          Palette.error);
      return;
    }

    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (c) => const LoadingView());

    String bookId = _generateUniqueCode();
    String handshakeToken = _generateUniqueCode();

    DateTime appointmentDateTime =
        DateTime.parse("${dateController.text} ${timeController.text}:00");

    call_api()
        .addBookings(
            contactpersonName.text,
            contactpersonPhonenumber.text,
            widget.userw.user_uid,
            "",
            "",
            "",
            "PENDING",
            _getItemName(),
            _getItemPrice(),
            widget.item['product_code'],
            widget.item['merchant_uid'],
            appointmentDateTime,
            DateTime.now(),
            widget.userw.authorization,
            widget.item['produc_front_images'],
            widget.item['produc_back_images'],
            widget.item['produc_side_images'],
            "pending",
            bookId,
            selectedMeetupLatLng!.latitude.toString(),
            selectedMeetupLatLng!.longitude.toString(),
            handshakeToken,
            meetUpLocation.text)
        .then((res) {
      Navigator.pop(context); // Close validation loader
      if (res['message'] == 'Booking added successful') {
        _scheduleAppointmentAlarm(appointmentDateTime);
        Get.offAll(() => BookPaymentMethodScreen(
            user: widget.userw,
            bookId: bookId,
            amount: _getBookingFee, // Dynamic fee calculation map integration
            merchant: merchant));
      }
    }).catchError((err) {
      Navigator.pop(
          context); // Fail-safe: Prevents indefinite system freezes on connection dropping
      customSnackBar(
          "System Failure",
          "Failed saving booking transaction registry records data.",
          Palette.error);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () {
              Get.back();
            }),
        title: const Text("Book Item For Inspection",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(2)),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Text("AGENT BOOKING FORM",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),

              _buildTextFormField(
                controller: contactpersonName,
                hintText: "Contact Person Name",
                labelText: "Full Name",
                icon: Icons.person,
              ),
              const SizedBox(height: 20),

              _buildTextFormField(
                controller: contactpersonPhonenumber,
                hintText: "Phone Number",
                labelText: "Phone",
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 20),

              TypeAheadField(
                controller: meetUpLocation,
                builder: (context, controller, focusNode) =>
                    _buildTextFormField(
                  controller: controller,
                  focusNode: focusNode,
                  hintText:
                      "Search meetup location to meet up with our agent...",
                  labelText: "Meetup Point",
                  icon: Icons.map,
                ),
                suggestionsCallback: (search) =>
                    _getLocationSuggestions(search),
                itemBuilder: (context, suggestion) => ListTile(
                  leading:
                      const Icon(Icons.location_on, color: Colors.deepPurple),
                  title: Text(suggestion['description']),
                ),
                onSelected: (suggestion) {
                  meetUpLocation.text = suggestion['description'];
                  _getPlaceDetails(suggestion['place_id']);
                },
              ),
              const SizedBox(height: 20),

              // DATE PICKER
              _buildDatePicker(),
              const SizedBox(height: 20),

              // TIME PICKER (Fixed Layout Gap)
              _buildTimePicker(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CartButtonAnn(
        // Dynamic visual text adjustment configuration
        title: 'BOOK NOW GHS ${_getBookingFee.toStringAsFixed(0)}',
        press: _handleBookingSubmit,
      ),
    );
  }

  // --- REUSABLE UI COMPONENT WIDGETS ---

  Widget _buildTextFormField({
    required TextEditingController controller,
    FocusNode? focusNode,
    required String hintText,
    required String labelText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        labelText: labelText,
        prefixIcon: Icon(icon, color: Colors.deepPurple),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      validator: (v) => v!.isEmpty ? "Required field parameter" : null,
    );
  }

  Widget _buildDatePicker() {
    return TextFormField(
      controller: dateController,
      readOnly: true,
      decoration: const InputDecoration(
        labelText: "Select Date",
        prefixIcon: Icon(Icons.calendar_today, color: Colors.deepPurple),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10))),
      ),
      onTap: () async {
        DateTime firstAllowedDate = DateTime.now().add(const Duration(days: 2));
        DateTime? picked = await showDatePicker(
            context: context,
            initialDate: firstAllowedDate,
            firstDate: firstAllowedDate,
            lastDate: DateTime(2101));
        if (picked != null) {
          setState(() {
            dateController.text = picked.toString().split(" ")[0];
          });
        }
      },
      validator: (v) => v!.isEmpty ? "Date parameter is required" : null,
    );
  }

  Widget _buildTimePicker() {
    return TextFormField(
      controller: timeController,
      readOnly: true,
      decoration: const InputDecoration(
        labelText: "Select Time",
        prefixIcon: Icon(Icons.access_time, color: Colors.deepPurple),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10))),
      ),
      onTap: () async {
        TimeOfDay? picked = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.now(),
        );
        if (picked != null) {
          setState(() {
            final hours = picked.hour.toString().padLeft(2, '0');
            final minutes = picked.minute.toString().padLeft(2, '0');
            timeController.text = "$hours:$minutes";
          });
        }
      },
      validator: (v) => v!.isEmpty ? "Time parameter is required" : null,
    );
  }
}
