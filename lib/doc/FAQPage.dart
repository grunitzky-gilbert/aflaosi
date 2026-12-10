import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'FAQItem.dart';

class FAQPage extends StatelessWidget {
  static const String routeName = '/questions';
  static Route route() {
    return MaterialPageRoute(
      settings: const RouteSettings(name: routeName),
      builder: (_) => const FAQPage(),
    );
  }

  const FAQPage({super.key});

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
                backgroundColor: const Color(0xFFF8F9FA),

      appBar: AppBar(
                backgroundColor: Colors.transparent,

        title: const Text('FAQ',
            style: TextStyle(
                fontSize: 20,
                color: Colors.black,
                fontWeight: FontWeight.bold)),
        elevation: 2.0,
           leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(5)),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(
            left: size.width > 1200 ? size.width * 0.1 : 0,
            right: size.width > 1200 ? size.width * 0.1 : 0),
        child: SizedBox(
          width: size.width > 1200 ? size.width * 0.6 : size.width,
          child: ListView(
            children: const [
              FAQItem(
                question: 'What is Aflaosi?',
                answer:
                    'Aflaosi is a web app and mobile app that enables users to sell, auction and shop whatever they need in a collaborative and secure way.',
              ),
              FAQItem(
                question: 'How do I use Aflaosi?',
                answer:
                    'To get started, simply download the app or visit https://aflaosi.com, register with your details, and start ordering.',
              ),
              FAQItem(
                question: 'Is there any hidden fee to use Aflaosi?',
                answer:
                    'No, buyer are not charge anything. Seller are however required to subscribe before they can sell',
              ),
              FAQItem(
                question: 'Where are the item sold on Aflaosi source from?',
                answer:
                    'The items sold on Aflaosi are sourced from https://business.aflaosi.com which is a webapp and android app developed by us to aid businesses sell their items and render services with ease',
              ),
              FAQItem(
                question: 'Is Aflaosi legit?',
                answer:
                    'Aflaosi is 100% legit. We are registered company and regulated by the commerce industry!',
              ),
              FAQItem(
                question: 'Which countries is Aflaosi available in?',
                answer: 'Aflaosi is available in every country world wide.',
              ),
              FAQItem(
                  question: 'Having problem registering?',
                  answer:
                      'There shouldn\'t be any problem with registration but if you encounter difficulty, contact customer support at support@aflaosi.com'),
              FAQItem(
                question: 'How to refund?',
                answer:
                    'To request for refund, contact us at support@aflaosi.com with you order id and we will refund your fund within 48 hours',
              ),
              FAQItem(
                question: 'What are the terms and conditions of using aflaosi?',
                answer:
                    'Our terms and conditions can be found on our website or in the app. Please review them carefully before using the app.',
              ),
              FAQItem(
                question: 'Who is the owner of Aflaosi?',
                answer:
                    'Aflaosi is owned by CodeVista LTD. A software company in Ghana',
              ),
              // Add more FAQ items as needed
            ],
          ),
        ),
      ),
    );
  }
}
