import 'package:aflaosi/Screens/f_payment_screen.dart';
import 'package:aflaosi/Screens/placeOrderScreen.dart';
import 'package:aflaosi/Screens/reviewAuction.dart';
import 'package:aflaosi/Widgets/cartAnnes.dart';
import 'package:aflaosi/Widgets/custom_snackbar.dart';
import 'package:aflaosi/models/order_product_model.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/theme/palette.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

class AuctionDeliveryInfoScreen extends StatefulWidget {
  final user_model user;
  final String orderID;
  final double total;
  AuctionDeliveryInfoScreen(
      {super.key,
      required this.user,
      required this.orderID,
      required this.total});
  @override
  AuctionDeliveryInfoScreenState createState() =>
      AuctionDeliveryInfoScreenState(
          user: this.user, orderID: this.orderID, total: this.total);
}

class AuctionDeliveryInfoScreenState extends State<AuctionDeliveryInfoScreen> {
  final user_model user;
  final String orderID;
  final double total;

  AuctionDeliveryInfoScreenState(
      {required this.user, required this.orderID, required this.total});
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _city = TextEditingController();
  final TextEditingController _countryCode = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  Map<String, String> countryCallingCodes = {
    'Afghanistan': '+93',
    'Albania': '+355',
    'Algeria': '+213',
    'Andorra': '+376',
    'Angola': '+244',
    'Antigua and Barbuda': '+1-268',
    'Argentina': '+54',
    'Armenia': '+374',
    'Australia': '+61',
    'Austria': '+43',
    'Azerbaijan': '+994',
    'Bahamas': '+1-242',
    'Bahrain': '+973',
    'Bangladesh': '+880',
    'Barbados': '+1-246',
    'Belarus': '+375',
    'Belgium': '+32',
    'Belize': '+501',
    'Benin': '+229',
    'Bhutan': '+975',
    'Bolivia': '+591',
    'Bosnia and Herzegovina': '+387',
    'Botswana': '+267',
    'Brazil': '+55',
    'Brunei': '+673',
    'Bulgaria': '+359',
    'Burkina Faso': '+226',
    'Burundi': '+257',
    'Cabo Verde': '+238',
    'Cambodia': '+855',
    'Cameroon': '+237',
    'Canada': '+1',
    'Central African Republic': '+236',
    'Chad': '+235',
    'Chile': '+56',
    'China': '+86',
    'Colombia': '+57',
    'Comoros': '+269',
    'Congo (Brazzaville)': '+242',
    'Congo (Kinshasa)': '+243',
    'Costa Rica': '+506',
    'Croatia': '+385',
    'Cuba': '+53',
    'Cyprus': '+357',
    'Czech Republic': '+420',
    'Denmark': '+45',
    'Djibouti': '+253',
    'Dominica': '+1-767',
    'Dominican Republic': '+1-809, +1-829, +1-849',
    'Ecuador': '+593',
    'Egypt': '+20',
    'El Salvador': '+503',
    'Equatorial Guinea': '+240',
    'Eritrea': '+291',
    'Estonia': '+372',
    'Eswatini': '+268',
    'Ethiopia': '+251',
    'Fiji': '+679',
    'Finland': '+358',
    'France': '+33',
    'Gabon': '+241',
    'Gambia': '+220',
    'Georgia': '+995',
    'Germany': '+49',
    'Ghana': '+233',
    'Greece': '+30',
    'Grenada': '+1-473',
    'Guatemala': '+502',
    'Guinea': '+224',
    'Guinea-Bissau': '+245',
    'Guyana': '+592',
    'Haiti': '+509',
    'Honduras': '+504',
    'Hungary': '+36',
    'Iceland': '+354',
    'India': '+91',
    'Indonesia': '+62',
    'Iran': '+98',
    'Iraq': '+964',
    'Ireland': '+353',
    'Israel': '+972',
    'Italy': '+39',
    'Jamaica': '+1-876',
    'Japan': '+81',
    'Jordan': '+962',
    'Kazakhstan': '+7',
    'Kenya': '+254',
    'Kiribati': '+686',
    'North Korea': '+850',
    'South Korea': '+82',
    'Kosovo': '+383',
    'Kuwait': '+965',
    'Kyrgyzstan': '+996',
    'Laos': '+856',
    'Latvia': '+371',
    'Lebanon': '+961',
    'Lesotho': '+266',
    'Liberia': '+231',
    'Libya': '+218',
    'Lithuania': '+370',
    'Luxembourg': '+352',
    'Macedonia (FYROM)': '+389',
    'Madagascar': '+261',
    'Malawi': '+265',
    'Malaysia': '+60',
    'Maldives': '+960',
    'Mali': '+223',
    'Malta': '+356',
    'Marshall Islands': '+692',
    'Mauritania': '+222',
    'Mauritius': '+230',
    'Mexico': '+52',
    'Micronesia': '+691',
    'Moldova': '+373',
    'Monaco': '+377',
    'Mongolia': '+976',
    'Montenegro': '+382',
    'Morocco': '+212',
    'Mozambique': '+258',
    'Myanmar (Burma)': '+95',
    'Namibia': '+264',
    'Nauru': '+674',
    'Nepal': '+977',
    'Netherlands': '+31',
    'New Zealand': '+64',
    'Nicaragua': '+505',
    'Niger': '+227',
    'Nigeria': '+234',
    'Norway': '+47',
    'Oman': '+968',
    'Pakistan': '+92',
    'Palau': '+680',
    'Panama': '+507',
    'Papua New Guinea': '+675',
    'Paraguay': '+595',
    'Peru': '+51',
    'Philippines': '+63',
    'Poland': '+48',
    'Portugal': '+351',
    'Qatar': '+974',
    'Romania': '+40',
    'Russia': '+7',
    'Rwanda': '+250',
    'Saint Kitts and Nevis': '+1-869',
    'Saint Lucia': '+1-758',
    'Saint Vincent and the Grenadines': '+1-784',
    'Samoa': '+685',
    'San Marino': '+378',
    'Sao Tome and Principe': '+239',
    'Saudi Arabia': '+966',
    'Senegal': '+221',
    'Serbia': '+381',
    'Seychelles': '+248',
    'Sierra Leone': '+232',
    'Singapore': '+65',
    'Slovakia': '+421',
    'Slovenia': '+386',
    'Solomon Islands': '+677',
    'Somalia': '+252',
    'South Africa': '+27',
    'South Sudan': '+211',
    'Spain': '+34',
    'Sri Lanka': '+94',
    'Sudan': '+249',
    'Suriname': '+597',
    'Sweden': '+46',
    'Switzerland': '+41',
    'Syria': '+963',
    'Tajikistan': '+992',
    'Tanzania': '+255',
    'Thailand': '+66',
    'Timor-Leste': '+670',
    'Togo': '+228',
    'Tonga': '+676',
    'Trinidad and Tobago': '+1-868',
    'Tunisia': '+216',
    'Turkey': '+90',
    'Turkmenistan': '+993',
    'Tuvalu': '+688',
    'Uganda': '+256',
    'Ukraine': '+380',
    'United Arab Emirates': '+971',
    'United Kingdom': '+44',
    'United States': '+1',
    'Uruguay': '+598',
    'Uzbekistan': '+998',
    'Vanuatu': '+678',
    'Vatican City': '+379',
    'Venezuela': '+58',
    'Vietnam': '+84',
    'Yemen': '+967',
    'Zambia': '+260',
    'Zimbabwe': '+263'
  };
  final List<String> _countries = [
    'Afghanistan',
    'Albania',
    'Algeria',
    'Andorra',
    'Angola',
    'Antigua and Barbuda',
    'Argentina',
    'Armenia',
    'Australia',
    'Austria',
    'Azerbaijan',
    'Bahamas',
    'Bahrain',
    'Bangladesh',
    'Barbados',
    'Belarus',
    'Belgium',
    'Belize',
    'Benin',
    'Bhutan',
    'Bolivia',
    'Bosnia and Herzegovina',
    'Botswana',
    'Brazil',
    'Brunei',
    'Bulgaria',
    'Burkina Faso',
    'Burundi',
    'Cabo Verde',
    'Cambodia',
    'Cameroon',
    'Canada',
    'Central African Republic',
    'Chad',
    'Chile',
    'China',
    'Colombia',
    'Comoros',
    'Congo (Brazzaville)',
    'Congo (Kinshasa)',
    'Costa Rica',
    'Croatia',
    'Cuba',
    'Cyprus',
    'Czech Republic',
    'Denmark',
    'Djibouti',
    'Dominica',
    'Dominican Republic',
    'Ecuador',
    'Egypt',
    'El Salvador',
    'Equatorial Guinea',
    'Eritrea',
    'Estonia',
    'Eswatini',
    'Ethiopia',
    'Fiji',
    'Finland',
    'France',
    'Gabon',
    'Gambia',
    'Georgia',
    'Germany',
    'Ghana',
    'Greece',
    'Grenada',
    'Guatemala',
    'Guinea',
    'Guinea-Bissau',
    'Guyana',
    'Haiti',
    'Honduras',
    'Hungary',
    'Iceland',
    'India',
    'Indonesia',
    'Iran',
    'Iraq',
    'Ireland',
    'Israel',
    'Italy',
    'Jamaica',
    'Japan',
    'Jordan',
    'Kazakhstan',
    'Kenya',
    'Kiribati',
    'North Korea',
    'South Korea',
    'Kosovo',
    'Kuwait',
    'Kyrgyzstan',
    'Laos',
    'Latvia',
    'Lebanon',
    'Lesotho',
    'Liberia',
    'Libya',
    'Lithuania',
    'Luxembourg',
    'Macedonia (FYROM)',
    'Madagascar',
    'Malawi',
    'Malaysia',
    'Maldives',
    'Mali',
    'Malta',
    'Marshall Islands',
    'Mauritania',
    'Mauritius',
    'Mexico',
    'Micronesia',
    'Moldova',
    'Monaco',
    'Mongolia',
    'Montenegro',
    'Morocco',
    'Mozambique',
    'Myanmar (Burma)',
    'Namibia',
    'Nauru',
    'Nepal',
    'Netherlands',
    'New Zealand',
    'Nicaragua',
    'Niger',
    'Nigeria',
    'Norway',
    'Oman',
    'Pakistan',
    'Palau',
    'Panama',
    'Papua New Guinea',
    'Paraguay',
    'Peru',
    'Philippines',
    'Poland',
    'Portugal',
    'Qatar',
    'Romania',
    'Russia',
    'Rwanda',
    'Saint Kitts and Nevis',
    'Saint Lucia',
    'Saint Vincent and the Grenadines',
    'Samoa',
    'San Marino',
    'Sao Tome and Principe',
    'Saudi Arabia',
    'Senegal',
    'Serbia',
    'Seychelles',
    'Sierra Leone',
    'Singapore',
    'Slovakia',
    'Slovenia',
    'Solomon Islands',
    'Somalia',
    'South Africa',
    'South Sudan',
    'Spain',
    'Sri Lanka',
    'Sudan',
    'Suriname',
    'Sweden',
    'Switzerland',
    'Syria',
    'Tajikistan',
    'Tanzania',
    'Thailand',
    'Timor-Leste',
    'Togo',
    'Tonga',
    'Trinidad and Tobago',
    'Tunisia',
    'Turkey',
    'Turkmenistan',
    'Tuvalu',
    'Uganda',
    'Ukraine',
  ];
  List<String> stripePaymentMethods = [
    // Credit/Debit Cards
    'Visa',
    'Mastercard',
    'American Express',
    'Discover',
    'Diners Club',
    'JCB',
    'UnionPay',
    'Cartes Bancaires',

    // Digital Wallets
    'Apple Pay',
    'Google Pay',
    'Microsoft Pay',
    'Click to Pay',
    'Alipay',
    'WeChat Pay',
    'GrabPay',
    'PayPal',

    // Bank Redirects & Direct Debit
    'SEPA Direct Debit',
    'ACH Debit',
    'iDEAL',
    'Bancontact',
    'EPS',
    'Giropay',
    'Przelewy24',
    'Sofort',
    'FPX',
    'BECS Direct Debit',

    // Buy Now, Pay Later
    'Klarna',
    'Afterpay',
    'Clearpay',
    'Affirm',

    // Bank Transfers & Vouchers
    'PIX',
    'Boleto',
    'Multibanco',
    'OXXO',
    'Konbini',

    // Local Payment Methods
    'PromptPay',
    'PayNow',
    'BLIK',
    'Swish',
    'Twint',
    'Vipps',
    'Alipay+ Partners',

    // Cryptocurrencies
    'USDC',
    'Bitcoin',
    'Ethereum',

    // Other Methods
    'Cash App Pay',
    'Revolut Pay',
    'Trustly',
    //MOBILE MONEY
    'MTN MOMO',
    'AIRTEL CASH',
    'TELECEL CASH',
    'M-PESA',
  ];
  String _selectedCountry = "Ghana";
  final String _selectPayment = "Visa";
  Map<String, List<order_product_model>> cartItemsByStore = {};
  List<String> merchantUid = [];
  Map<String, double> totalPriceByStore = {};
  //generate unique code for each product
  call_api callCenter = call_api();
  List<Map<String, dynamic>> orderStream = [];

  String _generateUniqueCode() {
    return const Uuid().v4().substring(0, 5);
  }

  _loadUserOrders(String OrderId) async {
    Map<String, dynamic> value =
        await callCenter.getOrderXxx(OrderId, user.authorization);
    if (value['message'] == 'Orders retrieved successfully') {
      value['data'].cast<Map<String, dynamic>>().forEach((element) {
        setState(() {
          orderStream.add(element);
        });
      });
    } else {
      customSnackBar("Error ", value['message'], Palette.error);
    }
  }

  Future<Position?> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print('Location services are disabled.');
      return null;
    }

    // Check permission
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        print('Location permission denied.');
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      print('Location permission permanently denied.');
      return null;
    }

    // Get current position
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  bool switchValue = false;
  Position? position;

  initState() {
    super.initState();
    setState(() {
      position = getCurrentLocation() as Position?;
    });
  }

  // double deliveryFee = totalPrice * 0.10;
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
                backgroundColor: const Color(0xFFF8F9FA),

        appBar: AppBar(
                          backgroundColor: Colors.transparent,

          title: const Text(
            'DELIVERY INFORMATION',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700),
          ),
          centerTitle: true,
          elevation: 4,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(4)),
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
                left: kIsWeb? size.width * 0.1 : 0,
                right: kIsWeb? size.width * 0.1 : 0,
                top: 16,
                bottom: 24),
            child: SizedBox(
              width:  size.width >1200 ? size.width * 0.6 : size.width,
              child: Form(
                key: _formKey,
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        const Text(
                          'PICKER ADDRESS',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _name,
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                            border: OutlineInputBorder(),
                            prefixIcon:
                                Icon(Icons.person, color: Colors.deepPurple),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please enter the recipient name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _selectedCountry,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (newValue) {
                            setState(() {
                              _selectedCountry = newValue!;
                            });
                          },
                          items: _countries.map((country) {
                            return DropdownMenuItem(
                              value: country,
                              child: Text(country),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          keyboardType: TextInputType.text,
                          decoration: const InputDecoration(
                            labelText: 'City',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.location_city,
                                color: Colors.deepPurple),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please enter recipient city';
                            }
                            return null;
                          },
                          controller: _city,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          keyboardType: TextInputType.streetAddress,
                          decoration: const InputDecoration(
                            labelText: 'Address',
                            border: OutlineInputBorder(),
                            prefixIcon:
                                Icon(Icons.home, color: Colors.deepPurple),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please enter recipient address';
                            }
                            return null;
                          },
                          controller: _address,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 72,
                          child: TextFormField(
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              labelText: 'Phone Number',
                              border: OutlineInputBorder(),
                              prefixIcon:
                                  Icon(Icons.phone, color: Colors.deepPurple),
                            ),
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Please enter recipient phone number';
                              }
                              return null;
                            },
                            controller: _phone,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile(
                            activeColor: Colors.deepPurple,
                            inactiveThumbColor: Colors.black,
                            title: const Text(
                              "SET AS DEFAULT DELIVERY ADDRESS",
                              style: TextStyle(color: Colors.black),
                            ),
                            value: switchValue,
                            onChanged: (value) async {
                              if (value) {
                                setState(() {
                                  switchValue = true;
                                });

                                call_api callCenter = call_api();
                                callCenter
                                    .addOrderAddress(
                                        DateTime.now(),
                                        _name.text,
                                        _address.text,
                                        countryCallingCodes[_selectedCountry]!,
                                        _phone.text,
                                        user.user_uid,
                                        orderID,
                                        _selectedCountry,
                                        _city.text,
                                        user.authorization,
                                        "Yes",
                                        position!.latitude,
                                        position!.longitude)
                                    .then((value12) {
                                  if (value12['message'] == "added") {
                                    customSnackBar("Delivery Address",
                                        value12['message'], Palette.success);
                                  } else {
                                    setState(() {
                                      switchValue = false;
                                    });
                                    customSnackBar("Delivery Address",
                                        value12['message'], Palette.error);
                                  }
                                });
                              } else {
                                call_api callCenter = call_api();

                                callCenter
                                    .addOrderAddress(
                                        DateTime.now(),
                                        _name.text,
                                        _address.text,
                                        countryCallingCodes[_selectedCountry]!,
                                        _phone.text,
                                        user.user_uid,
                                        orderID,
                                        _selectedCountry,
                                        _city.text,
                                        user.authorization,
                                        "No",
                                        position!.latitude,
                                        position!.longitude)
                                    .then((value12) {
                                  if (value12['message'] == "added") {
                                    setState(() {
                                      switchValue = false;
                                    });
                                    customSnackBar("Delivery Address",
                                        value12['message'], Palette.success);
                                  } else {
                                    customSnackBar("Delivery Address",
                                        value12['message'], Palette.error);
                                  }
                                });
                              }
                            }),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: CartButtonAnn(
                              title: 'PROCEED ',
                              press: () async {
                                if (!switchValue) {
                                  call_api callCenter = call_api();
                                  callCenter
                                      .addOrderAddress(
                                          DateTime.now(),
                                          _name.text,
                                          _address.text,
                                          countryCallingCodes[
                                              _selectedCountry]!,
                                          _phone.text,
                                          user.user_uid,
                                          orderID,
                                          _selectedCountry,
                                          _city.text,
                                          user.authorization,
                                          "No",
                                          position!.latitude,
                                          position!.longitude)
                                      .then((value12) {
                                    if (value12['message'] == "added") {
                                      setState(() {
                                        switchValue = false;
                                      });
                                      customSnackBar("Delivery Address",
                                          value12['message'], Palette.success);
                                    } else {
                                      customSnackBar("Delivery Address",
                                          value12['message'], Palette.error);
                                    }
                                  });
                                  customSnackBar(
                                      "Default Address",
                                      "You are not set this address as default address",
                                      Palette.warning);
                                }
                                await _loadUserOrders(orderID);
                                Map<String, dynamic> notificationData = {
                                  'date': DateTime.now().toIso8601String(),
                                  'user_name': _name.text,
                                  'address': _address.text,
                                  'countryCode':
                                      countryCallingCodes[_selectedCountry],
                                  'phone': _phone.text,
                                  'userId': user.user_uid,
                                  'orderID': orderID,
                                  'country': _selectedCountry,
                                  'city': _city.text,
                                  'default': "${switchValue}",
                                  "latitude": position!.latitude,
                                  "longitude": position!.longitude
                                };
                                double delivery_fee =
                                    double.parse("${total}") * (10 / 100);

                                Get.offAll(() => ReviewAuctionScreen(
                                      user: user,
                                      orderID: orderID,
                                      product: orderStream,
                                      bid: total,
                                      deliveryFee: delivery_fee,
                                      daliveryAddress: notificationData,
                                    ));
                              }),
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ));
  }
}
