import 'package:aflaosi/doc/FAQPage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aflaosi/Widgets/custom_snackbar.dart';
import 'package:aflaosi/authentication/login.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/theme/palette.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:aflaosi/Screens/DashBoard.dart';

class ProfileSettingsScreen extends StatefulWidget {
  final user_model user;
  const ProfileSettingsScreen({super.key, required this.user});

  @override
  _ProfileSettingsScreenState createState() =>
      _ProfileSettingsScreenState(user: user);
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  final user_model user;
  _ProfileSettingsScreenState({required this.user});

  bool disableChats = false;
  bool disableFeedback = false;
  Widget? screen;
  imGoingBack() {
    Get.back();
  }

  @override
  void initState() {
    // TODO: implement initState
    setState(() {
      screen = personalDetails(
        user: user,
      );
    });
    super.initState();
  }

  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
                backgroundColor: const Color(0xFFF8F9FA),

      key: scaffoldKey,
      appBar: AppBar(
                        backgroundColor: Colors.transparent,

        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.black),
          onPressed: () {
            scaffoldKey.currentState!.openDrawer();
          },
        ),
        title: const Text('SETTINGS',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(8)),
        ),
      ),
      drawer: Drawer(
        child: SingleChildScrollView(
          child: Column(
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: Colors.deepPurple.shade50),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.deepPurple,
                      radius: 28,
                      backgroundImage: MemoryImage(
                          call_api().convertBufferToUint8List(user.user_photo)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.user_name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(user.user_email,
                              style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.home, color: Colors.deepPurple),
                title: const Text('HOME'),
                onTap: () {
                  Get.offAll(() => HomePage());
                },
              ),
              ListTile(
                leading: const Icon(Icons.person, color: Colors.deepPurple),
                title: const Text('PERSONAL DETAILS'),
                onTap: () {
                  setState(() {
                    screen = personalDetails(
                      user: user,
                    );
                  });
                  Get.back();
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.location_city, color: Colors.deepPurple),
                title: const Text('ADDRESS'),
                onTap: () {
                  setState(() {
                    screen = businessDetails(
                      user: user,
                    );
                  });
                  Get.back();
                },
              ),
              ListTile(
                leading: const Icon(Icons.phone, color: Colors.deepPurple),
                title: const Text('CHANGE PHONE NUMBER'),
                onTap: () {
                  setState(() {
                    screen = ChangeBusinessPhone(
                      userx: user,
                    );
                  });
                  Get.back();
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.help_outline, color: Colors.deepPurple),
                title: const Text('FAQ'),
                onTap: () {
                  Get.to(() => const FAQPage());
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.deepPurple),
                title: const Text('DELETE ACCOUNT'),
                onTap: () {
                  call_api callCenter = call_api();
                  callCenter
                      .deleteBuyer(user.user_uid, user.authorization)
                      .then((value) {
                    if (value['message'] == 'Buyer deleted') {
                      customSnackBar("User account", "Deleted successful",
                          Palette.success);
                      Get.offAll(() => const LoginScreen());
                    } else {
                      customSnackBar(
                          "User account", value['message'], Palette.success);
                    }
                  });
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.offline_bolt, color: Colors.deepPurple),
                title: const Text('Sign Out'),
                onTap: () async {
                  final prefs = await SharedPreferences.getInstance();
                  prefs.remove("buyer");
                  Get.offAll(() => const LoginScreen());
                },
              ),
              ListTile(
                leading: const Icon(Icons.share, color: Colors.deepPurple),
                title: const Text('Invite Friends'),
                onTap: () {
                  const playStoreUrl =
                      'https://play.google.com/store/apps/details?id=com.codevista.aflaosi';
                  Share.share(
                      "A friend invite you to on aflaosi from google play! $playStoreUrl");
                },
              ),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(
            left: size.width > 1200 ? size.width * 0.2 : 0,
            right: size.width > 1200 ? size.width * 0.2 : 0,
            top: 12,
            bottom: 12),
        child: Center(
          child: SizedBox(
            width: size.width > 1200 ? size.width * 0.6 : size.width,
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: screen!,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class businessDetails extends StatelessWidget {
  final user_model user;
  businessDetails({Key? key, required this.user});
  final call_api callCenter = call_api();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Contact Details",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Profile Picture
            Center(
              child: Stack(
                children: [
                  Material(
                    borderRadius: const BorderRadius.all(
                      Radius.circular(30),
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: InkWell(
                      onTap: () {},
                      child: Image.memory(
                        callCenter.convertBufferToUint8List(user.user_photo),
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              keyboardType: TextInputType.phone,
              initialValue: user.user_phone_number,
              obscureText: false,
              cursorColor: Palette.cursor,
              decoration: const InputDecoration(
                labelText: "Phone",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              keyboardType: TextInputType.text,
              initialValue: user.user_country,
              obscureText: false,
              cursorColor: Palette.cursor,
              decoration: const InputDecoration(
                labelText: "Country",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              keyboardType: TextInputType.text,
              initialValue: user.user_city,
              obscureText: false,
              cursorColor: Palette.cursor,
              decoration: const InputDecoration(
                labelText: "City",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class ChangeBusinessPhone extends StatelessWidget {
  final user_model userx;
  ChangeBusinessPhone({super.key, required this.userx});
  final TextEditingController phone_controller = TextEditingController();
  final call_api callCenter = call_api();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Change Phone Number",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      call_api callCneter = call_api();
                      callCneter.Update_user_phone(userx.user_uid,
                              phone_controller.text, userx.authorization)
                          .then((value) {
                        if (value['message'] == 'user phone upadated.') {
                          customSnackBar(
                              "Phone Number ",
                              "Your  phone number has been change",
                              Palette.success);
                          Get.back();
                        } else {
                          customSnackBar(
                              "Phone Number ", value['message'], Palette.error);
                        }
                      });
                    },
                    icon: const Icon(Icons.save, color: Colors.white),
                    label: const Text("Save"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: Stack(
                children: [
                  Material(
                    borderRadius: const BorderRadius.all(
                      Radius.circular(30),
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: InkWell(
                      onTap: () {},
                      child: Image.memory(
                        callCenter.convertBufferToUint8List(userx.user_photo),
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  /* Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: () {
                        // Add image picker logic
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color:Colors.deepPurple,
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(5),
                        child: const Icon(
                          Icons.edit,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),*/
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Profile Picture
            // Form Fields
            TextFormField(
              keyboardType: TextInputType.phone,
              initialValue: userx.user_phone_number,
              obscureText: false,
              cursorColor: Palette.cursor,
              decoration: const InputDecoration(
                labelText: " Phone Number",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChangePassword extends StatelessWidget {
  final user_model user;
  //final TextEditingController controller;
  const ChangePassword({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Change Password",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Changes saved successfully!"),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  icon: const Icon(Icons.save, color: Colors.white),
                  label: const Text("Save"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Profile Picture
            // Form Fields
            TextFormField(
              keyboardType: TextInputType.text,
              initialValue: user.user_password,
              obscureText: true,
              cursorColor: Palette.cursor,
              decoration: const InputDecoration(
                labelText: "Enter New Password",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class personalDetails extends StatelessWidget {
  final user_model user;
  personalDetails({super.key, required this.user});
  final TextEditingController name_controller = TextEditingController();
  final TextEditingController phone_controller = TextEditingController();
  final call_api callCenter = call_api();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Personal details",
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black),
                ),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (name_controller.text.isNotEmpty) {
                        callCenter.Update_user_name(user.user_uid,
                                name_controller.text, user.authorization)
                            .then((value) {
                          if (value['message'] == 'user name updated.') {
                            customSnackBar("Personal Details", value['message'],
                                Palette.success);
                          } else {
                            customSnackBar("Entry Error", value['message'],
                                Palette.success);
                          }
                        });
                      } else {
                        customSnackBar("Entry Error",
                            "Name Field can not be black", Palette.success);
                      }
                    },
                    icon: const Icon(Icons.save, color: Colors.white),
                    label: const Text("Save"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Profile Picture
            Center(
              child: Stack(
                children: [
                  Material(
                    borderRadius: const BorderRadius.all(
                      Radius.circular(30),
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: InkWell(
                      onTap: () {},
                      child: Image.memory(
                        callCenter.convertBufferToUint8List(user.user_photo),
                        // base64Decode(user.user_photo),
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Form Fields
            TextFormField(
              initialValue: user.user_name,
              obscureText: false,
              cursorColor: Palette.cursor,
              decoration: const InputDecoration(
                labelText: "Name",
                border: OutlineInputBorder(),
              ),
              //controller: name_controller,
            ),
          ],
        ),
      ),
    );
  }
}
