import 'package:flutter/material.dart';
import 'package:get/get.dart';


class ReturnAndRefundPolicyPage extends StatelessWidget {
  const ReturnAndRefundPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
                backgroundColor: const Color(0xFFF8F9FA),

      appBar: AppBar(
                        backgroundColor: Colors.transparent,

        title: const Text('Return and Refund Policy',style: TextStyle(
                fontSize: 20,
                color: Colors.black,
                fontWeight: FontWeight.bold)),
        centerTitle: true,

   elevation: 2.0,
               leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () {
              Get.back();
            }),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(5)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Aflaosi Return & Refund Policy',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Effective Date: May 5, 2026',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const Divider(height: 24, thickness: 1.5),

            _buildSectionHeader('1. Overview'),
            _buildSectionText(
              'At Aflaosi, our return and refund guidelines are structured to accommodate the diverse '
              'nature of the items listed on our platform, protecting both buyers and independent vendors.',
            ),

            _buildSectionHeader('2. Physical Asset Inspections'),
            _buildSectionText(
              'For high-value assets such as cars, land, and houses, buyers are required to book an inspection '
              'with our field agents before purchase. All transactions on these items are finalized only '
              'after the buyer confirms satisfaction during the inspection.',
            ),

            _buildSectionHeader('3. Direct Orders & Escrow Protection'),
            _buildSectionText(
              'For standard products such as dresses, phones, laptops, and electronics, items are ordered directly '
              'without prior booking. To ensure security, all funds paid for direct orders are held in our secure '
              'escrow system until the delivery is completed.',
            ),

            _buildSectionHeader('4. 48-Hour Return and Refund Window'),
            _buildSectionText(
              'Once the seller indicates that the direct item has been delivered:',
            ),
            _buildBulletPoint(
              'The buyer has up to 48 hours to confirm the delivery or request a refund.',
            ),
            _buildBulletPoint(
              'Refund requests are permitted if the item arrives with defects, is damaged, or does not match the product listing.',
            ),
            _buildBulletPoint(
              'If no action is taken within 48 hours of the delivery update, the escrow payment is released to the seller.',
            ),

            _buildSectionHeader('5. Non-Returnable Items'),
            _buildBulletPoint('Items that have been opened, modified, or used after the 48-hour window without prior notification.'),
            _buildBulletPoint('Digital goods or custom-configured products.'),

            _buildSectionHeader('6. Contact Us'),
            _buildSectionText(
              'If you have questions about escrow disputes, inspections, or require assistance with a return:',
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.deepPurple.shade100),
              ),
              child: const Row(
                children: [
                  Icon(Icons.email, color: Colors.deepPurple),
                  SizedBox(width: 12),
                  Text(
                    'support@aflaosi.com',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.deepPurple,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 6.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.deepPurple,
        ),
      ),
    );
  }

  Widget _buildSectionText(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        color: Colors.black54,
        height: 1.4,
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0, left: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, color: Colors.black54, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}