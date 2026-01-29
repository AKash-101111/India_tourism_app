import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tamil_nadu_tourism/core/theme/app_colors.dart';
import 'package:tamil_nadu_tourism/core/theme/app_text_styles.dart';
import 'package:tamil_nadu_tourism/features/booking/data/repositories/bookings_repository.dart';

class BookingHistoryScreen extends ConsumerWidget {
  const BookingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(bookingHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text("Booking History", style: AppTextStyles.displayMedium.copyWith(fontSize: 20)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: bookingsAsync.when(
        data: (bookings) {
          if (bookings.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.history_outlined, size: 64, color: AppColors.textSecondary),
                  const SizedBox(height: 16),
                  Text("No historical bookings found.", style: AppTextStyles.bodyLarge),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              final booking = bookings[index];
              final date = (booking['date'] as Timestamp?)?.toDate() ?? DateTime.now();
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(26),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.hotel, color: AppColors.primary),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(booking['hotelName'] ?? 'Unknown Hotel', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text("${date.day}/${date.month}/${date.year}", style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text("₹${booking['price']}", style: AppTextStyles.bodyLarge.copyWith(color: AppColors.primary)),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: booking['status'] == 'Upcoming' ? Colors.green.withAlpha(51) : Colors.white10,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            booking['status'] ?? 'Completed',
                            style: TextStyle(
                              fontSize: 10,
                              color: booking['status'] == 'Upcoming' ? Colors.green : Colors.white60,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text("Error: $err")),
      ),
    );
  }
}
