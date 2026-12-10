import 'package:aflaosi/Screens/myAuctionList.dart';
import 'package:aflaosi/Widgets/cartAnnes.dart';
import 'package:aflaosi/Widgets/custom_button.dart';
import 'package:aflaosi/Widgets/custom_snackbar.dart';
import 'package:aflaosi/Widgets/loading_view.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/theme/palette.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

class auctionItem extends StatefulWidget {
  final user_model vendor;
  const auctionItem({super.key, required this.vendor});
  @override
  State<auctionItem> createState() => _auctionItemState(vendor: vendor);
}

class _auctionItemState extends State<auctionItem> {
  final user_model vendor;
  _auctionItemState({required this.vendor});
  String? selectedItem;
  String? description;
  String? auction_code;
  TextEditingController auctionPrice = TextEditingController();
  TextEditingController auctionDes = TextEditingController();
  TextEditingController auctionName = TextEditingController();
  TextEditingController auctionColor = TextEditingController();
  TextEditingController auctionSize = TextEditingController();
  XFile? imageFront;
  Uint8List? _imageFront;
  XFile? imageBack;
  Uint8List? _imageBack;
  XFile? imageSide;
  Uint8List? _imageSide;
  final ImagePicker _picker = ImagePicker();
  DateTime? _startDate;
  DateTime? _endDate;

  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd HH:mm');
  //generate unique code for each product
  String _generateUniqueCode() {
    return const Uuid().v4();
  }

  Future<void> _pickStartDate() async {
    DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );

    if (picked != null) {
      final TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (time != null) {
        setState(() {
          _startDate = DateTime(
              picked.year, picked.month, picked.day, time.hour, time.minute);
        });
      }
    }
  }

  Future<void> _pickEndDate() async {
    DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? (_startDate ?? now),
      firstDate: _startDate ?? now,
      lastDate: DateTime(now.year + 5),
    );

    if (picked != null) {
      final TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (time != null) {
        setState(() {
          _endDate = DateTime(
              picked.year, picked.month, picked.day, time.hour, time.minute);
        });
      }
    }
  }

  //front image
  imageFrontPicture(BuildContext context) async {
    if (kIsWeb) {
      imageFront = await _picker.pickImage(source: ImageSource.gallery);
      imageFront!.readAsBytes().then((value) {
        setState(() {
          _imageFront = value;
        });
      });
    } else {
      imageFront = await _picker.pickImage(source: ImageSource.gallery);
      imageFront!.readAsBytes().then((value) {
        setState(() {
          _imageFront = value;
        });
      });
    }
  }

  //back image
  imageBackPicture(BuildContext context) async {
    if (kIsWeb) {
      imageBack = await _picker.pickImage(source: ImageSource.gallery);
      imageBack!.readAsBytes().then((value) {
        setState(() {
          _imageBack = value;
        });
      });
    } else {
      imageBack = await _picker.pickImage(source: ImageSource.gallery);
      imageBack!.readAsBytes().then((value) {
        setState(() {
          _imageBack = value;
        });
      });
    }
  }

  //back other
  imageSidePicture(BuildContext context) async {
    if (kIsWeb) {
      imageSide = await _picker.pickImage(source: ImageSource.gallery);
      imageSide!.readAsBytes().then((value) {
        setState(() {
          _imageSide = value;
        });
      });
    } else {
      imageSide = await _picker.pickImage(source: ImageSource.gallery);
      imageSide!.readAsBytes().then((value) {
        setState(() {
          _imageSide = value;
        });
      });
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
            }),
        title: const Text(
          'REQUEST ITEM',
          style: TextStyle(color: Colors.black),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(2)),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
              left: kIsWeb ? size.width * 0.1 : 0,
              right: kIsWeb ? size.width * 0.1 : 0),
          child: SizedBox(
            width: size.width > 1200 ? size.width * 0.6 : size.width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  height: 10,
                ),
                const Text(
                  'Tell us what you want to buy',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                TextFormField(
                  keyboardType: TextInputType.text,
                  controller: auctionName,
                  decoration: const InputDecoration(
                    labelText: 'Item Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.info, color: Colors.deepPurple),
                  ),
                  validator: (value) {
                    if (value == "") {
                      return 'Please enter the name of the item';
                    }
                    return null;
                  },
                  onSaved: (value) {},
                ),
                const SizedBox(
                  height: 20,
                ),
                TextFormField(
                  keyboardType: TextInputType.text,
                  controller: auctionColor,
                  decoration: const InputDecoration(
                    labelText: 'Item color',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.color_lens_outlined,
                        color: Colors.deepPurple),
                  ),
                  validator: (value) {
                    if (value == "") {
                      return 'Please provide the color of the item';
                    }
                    return null;
                  },
                  onSaved: (value) {},
                ),
                const SizedBox(
                  height: 20,
                ),
                TextFormField(
                  keyboardType: TextInputType.text,
                  controller: auctionSize,
                  decoration: const InputDecoration(
                    labelText: 'Item Size',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.format_size_outlined,
                        color: Colors.deepPurple),
                  ),
                  validator: (value) {
                    if (value == "") {
                      return 'Please provide the size of the item if applicable';
                    }
                    return null;
                  },
                  onSaved: (value) {},
                ),
                const SizedBox(
                  height: 20,
                ),
                TextFormField(
                  keyboardType: TextInputType.text,
                  controller: auctionDes,
                  decoration: const InputDecoration(
                    labelText: 'Item description',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.details, color: Colors.deepPurple),
                  ),
                  validator: (value) {
                    if (value == "") {
                      return 'Please provide the item description';
                    }
                    return null;
                  },
                  onSaved: (value) {},
                ),
                const SizedBox(
                  height: 20,
                ),
                TextFormField(
                  keyboardType: TextInputType.number,
                  controller: auctionPrice,
                  decoration: InputDecoration(
                      labelText: 'Budget(GHS)',
                      hintText: "Tell us your budget(\GHS)",
                      contentPadding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      prefixIcon: const Icon(Icons.price_check,
                          color: Colors.deepPurple)),
                  validator: (value) {
                    if (value == "") {
                      return 'Please tell us how much you ';
                    }
                    return null;
                  },
                  onSaved: (value) {},
                ),
                const SizedBox(
                  height: 20,
                ),
                Row(
                  children: [
                    CustomButton(
                        text: "Pick Front Image of Item",
                        onTap: () {
                          imageFrontPicture(context);
                        }),
                    imageFront != null
                        ? SizedBox(
                            child: Image.memory(_imageFront!,
                                height: 50, width: 50))
                        : const SizedBox.shrink(),
                  ],
                ),
                const SizedBox(
                  height: 20,
                ),
                Row(
                  children: [
                    CustomButton(
                        text: "Pick Back Image of Item",
                        onTap: () {
                          imageBackPicture(context);
                        }),
                    imageBack != null
                        ? SizedBox(
                            child: Image.memory(_imageBack!,
                                height: 50, width: 50))
                        : const SizedBox.shrink(),
                  ],
                ),
                const SizedBox(
                  height: 20,
                ),
                Row(
                  children: [
                    CustomButton(
                        text: "Pick Side Image of Item",
                        onTap: () {
                          imageSidePicture(context);
                        }),
                    imageSide != null
                        ? SizedBox(
                            child: Image.memory(_imageSide!,
                                height: 50, width: 50))
                        : const SizedBox.shrink(),
                  ],
                ),
                const SizedBox(
                  height: 20,
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: Icon(Icons.calendar_today),
                  title: Text(_startDate != null
                      ? 'Start: ${_dateFormat.format(_startDate!)}'
                      : 'Select Start Date'),
                  onTap: _pickStartDate,
                ),
                ListTile(
                  leading: Icon(Icons.calendar_today),
                  title: Text(_endDate != null
                      ? 'End: ${_dateFormat.format(_endDate!)}'
                      : 'Select End Date'),
                  onTap: _pickEndDate,
                ),
                const SizedBox(height: 20),
                CartButtonAnn(
                    title: 'SUBMIT',
                    press: () {
                      // Show loader dialog
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            content: SizedBox(
                              width: 100,
                              height: 100,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  LoadingView(),
                                  SizedBox(height: 20),
                                  Text("Adding Item..."),
                                ],
                              ),
                            ),
                          );
                        },
                      );

                      //add item to auctionedItem
                      if (imageBack != null &&
                          imageSide != null &&
                          imageFront != null) {
                        call_api callCenter = call_api();

                        callCenter
                            .addAuction(
                          double.parse(auctionPrice.text),
                          auctionName.text,
                          auctionDes.text,
                          _generateUniqueCode(),
                          vendor.user_uid,
                          auctionColor.text,
                          auctionSize.text,
                          vendor.authorization,
                          _imageFront!,
                          _imageBack!,
                          _imageSide!,
                          _startDate!,
                          _endDate!,
                        )
                            .then((value) {
                          Navigator.of(context).pop(); // Close loader
                          if (value['message'] ==
                              'Auction Item added successful') {
                            customSnackBar("Item ", "Auctioned successfully",
                                Palette.success);
                            Get.to(() => myAuctionList(
                                  merchant: vendor,
                                ));
                          } else {
                            customSnackBar(
                                "Error!", value['message'], Palette.error);
                          }
                        });
                      } else {
                        Navigator.of(context).pop(); // Close loader

                        customSnackBar(
                            "Error!", "Fields must not be null", Palette.error);
                      }
                    }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
