import 'package:aflaosi/Widgets/custom_snackbar.dart';
import 'package:aflaosi/Widgets/loading_view.dart';
import 'package:aflaosi/models/r_item_model.dart';
import 'package:aflaosi/models/review_model.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/theme/palette.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ReviewScreen extends StatefulWidget {
  final String merchantId;
  final String customerId;
  final String orderID;
  final double totalAmount;
  final user_model user;
  const ReviewScreen(
      {super.key,
      required this.merchantId,
      required this.customerId,
      required this.orderID,
      required this.totalAmount,
      required this.user});

  @override
  _ReviewScreenState createState() => _ReviewScreenState(
      merchantId: merchantId,
      customerId: customerId,
      orderID: orderID,
      totalAmount: totalAmount,
      user: user);
}

class _ReviewScreenState extends State<ReviewScreen> {
  final String merchantId;
  final String customerId;
  final String orderID;
  final double totalAmount;
  final user_model user;

  _ReviewScreenState(
      {required this.merchantId,
      required this.customerId,
      required this.orderID,
      required this.totalAmount,
      required this.user});

  bool? received;
  DateTime? receivedDate;
  double rating = 0;
  final TextEditingController commentController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  final _reviewController = TextEditingController();
  double _rating = 0.0;
  bool loading = false;
  List merchant_ids = [];
  Future<void> _showAlertDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return LoadingView();
      },
    ).then((_) {
      if (!loading) {
        Navigator.of(context).pop();
      }
    });
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => receivedDate = picked);
  }

  Future<void> _submitReview() async {
    if (received == null ||
        (received == true && receivedDate == null) ||
        rating == 0) {
      customSnackBar(
          "Review", "Please complete all required fields", Palette.error);
      return;
    }

    final review = {
      'received': received,
      'receivedDate': receivedDate != null ? receivedDate.toString() : null,
      'rating': rating,
      'comment': commentController.text.trim(),
    };
    call_api api = new call_api();
    String status = received! ? "yes" : "no";
    Map<String, dynamic> data = await api.addReview(
        merchantId,
        status,
        customerId,
        rating,
        commentController.text.trim(),
        receivedDate!,
        orderID,
        user.authorization);
    if (data['message'] == 'Review added successfully') {
      customSnackBar(
          "Review", "Thank you for adding a review", Palette.success);
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
                      backgroundColor: const Color(0xFFF8F9FA),

      appBar: AppBar(
                        backgroundColor: Colors.transparent,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Get.back();
          },
        ),
        title: const Text(
          'LEAVE REVIEW',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(8.0)),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(
          left: kIsWeb ? size.width * 0.1 : 0,
          right: kIsWeb ? size.width * 0.1 : 0,
          top: 12,
          bottom: 12,
        ),
        child: Center(
          child: SizedBox(
            width: size.width >1200 ? size.width * 0.6 : size.width,
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Did you receive the package?',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        ChoiceChip(
                          label: const Text('Yes'),
                          selected: received == true,
                          onSelected: (_) => setState(() => received = true),
                          backgroundColor: Colors.grey.shade200,
                          selectedColor: Colors.deepPurple.shade300,
                          labelStyle: TextStyle(
                            color:
                                received == true ? Colors.white : Colors.black,
                            fontWeight: FontWeight.w500,
                          ),
                          elevation: 2,
                        ),
                        const SizedBox(width: 12),
                        ChoiceChip(
                          label: const Text('No'),
                          selected: received == false,
                          onSelected: (_) => setState(() => received = false),
                          backgroundColor: Colors.grey.shade200,
                          selectedColor: Colors.deepPurple.shade300,
                          labelStyle: TextStyle(
                            color:
                                received == false ? Colors.white : Colors.black,
                            fontWeight: FontWeight.w500,
                          ),
                          elevation: 2,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Date received
                    if (received == true) ...[
                      const Text(
                        'Which date did you receive the package?',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 10),
                      InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                receivedDate == null
                                    ? 'Select Date'
                                    : DateFormat('yyyy-MM-dd')
                                        .format(receivedDate!),
                                style: TextStyle(
                                  fontSize: 16,
                                  color: receivedDate == null
                                      ? Colors.grey
                                      : Colors.black,
                                ),
                              ),
                              const Icon(Icons.calendar_today, size: 18),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Rating
                    const Text(
                      'Between 1 to 5, how do you rate this business?',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          return GestureDetector(
                            onTap: () => setState(() => rating = index + 1.0),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              child: Icon(
                                Icons.star,
                                color: index < rating
                                    ? Colors.amber.shade600
                                    : Colors.grey.shade400,
                                size: 40,
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Comment
                    const Text(
                      'Add Comment (optional)',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: commentController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Write your experience here...',
                        hintStyle: TextStyle(color: Colors.grey.shade500),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                              color: Colors.deepPurple, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            setState(() {
                              loading = true;
                            });
                            loading ? _showAlertDialog() : null;
                            _submitReview();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 4,
                        ),
                        child: const Text(
                          'Submit Review',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
