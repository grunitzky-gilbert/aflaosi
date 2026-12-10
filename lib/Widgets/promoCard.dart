import 'package:flutter/material.dart';

class PromoCard extends StatelessWidget {
  final String image;
  final String title;
  final String description;
  final VoidCallback onPressed;

  const PromoCard({
    super.key,
    required this.image,
    required this.title,
    required this.description,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        // Use a clean margin for spacing within a list/carousel
        margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              spreadRadius: 2,
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
          image: DecorationImage(
            // Use a FadeInImage for a smoother loading experience
            image: NetworkImage(image),
            fit: BoxFit.cover,
            // You could add a placeholder here if needed, but NetworkImage works
          ),
        ),
        child: Container(
          // Inner container for the overlay and text content
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15.0),
            gradient: LinearGradient(
              // Gradient optimized for readability of text at the bottom
              colors: [
                Colors.transparent,
                Colors.black.withOpacity(0.1),
                Colors.black.withOpacity(0.7),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.5, 0.7, 1.0], // Control the gradient intensity
            ),
          ),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20.0, // Slightly larger, bolder title
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [ // Add a subtle shadow for better contrast
                    Shadow(blurRadius: 4.0, color: Colors.black, offset: Offset(1, 1))
                  ],
                ),
              ),
              const SizedBox(height: 4), // Add spacing between title and description
              Text(
                description,
                style: const TextStyle(
                  fontSize: 14.0,
                  color: Colors.white70, // Slightly subdued color for description
                  shadows: [
                    Shadow(blurRadius: 4.0, color: Colors.black, offset: Offset(1, 1))
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
