import 'package:aflaosi/Widgets/ProductAvailabilityTag.dart';
import 'package:flutter/material.dart';

class AuctionProductInfo extends StatelessWidget {
  const AuctionProductInfo({
    super.key,
    required this.title,
    required this.auctionPrice,
    required this.description,
    required this.size,
    required this.rating,
    required this.quantity,
    required this.numOfReviews,
    required this.isAvailable,
    required this.color,
  });

  final String title, description, color, size;
  final double rating, auctionPrice;
  final int numOfReviews, quantity;
  final bool isAvailable;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ProductAvailabilityTag(
                    isAvailable: quantity < 1 ? false : true),
                const SizedBox(width: 8),
                if (quantity != 0)
                  Text(
                    " $quantity".toUpperCase(),
                    style: const TextStyle(fontSize: 12, color: Colors.black87),
                  ),
                const Spacer(),
                Row(
                  children: [
                    const Icon(Icons.star, size: 18, color: Colors.amber),
                    const SizedBox(width: 6),
                    Text(
                      "$rating",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "($numOfReviews)",
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title.trim(),
              maxLines: 2,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
            ),
            const SizedBox(height: 10),
            Text(
              "GHS${auctionPrice.toStringAsFixed(2)}",
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.deepPurple,
                    fontSize: 16,
                  ),
            ),
            const SizedBox(height: 10),
            if (color != "")
              Row(
                children: [
                  const Icon(
                    Icons.color_lens,
                    size: 18,
                    color: Colors.deepPurple,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    color.toUpperCase(),
                    style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black87,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            if (color != "") const SizedBox(height: 8),
            if (size != "")
              Row(
                children: [
                  const Icon(
                    Icons.photo_size_select_large_outlined,
                    size: 18,
                    color: Colors.deepPurple,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    size.toUpperCase(),
                    style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black87,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            const SizedBox(height: 12),
            const Text("DESCRIPTION",
                style: TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(description,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Colors.black87)),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}
