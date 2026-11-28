import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../business_logic/services/notification_service.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

class NotificationSheet extends StatelessWidget {
  const NotificationSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const NotificationSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifService = Provider.of<NotificationService>(context);
    final notifications = notifService.notifications;

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text('Notifikasi', style: AppTextStyles.heading2),
                    if (notifService.unreadCount > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.danger,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${notifService.unreadCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                TextButton(
                  onPressed: () {
                    notifService.markAllAsRead();
                  },
                  child: const Text('Tandai Semua Dibaca'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: notifications.isEmpty
                ? const Center(
                    child: Text('Tidak ada notifikasi baru'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: notifications.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = notifications[index];
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: item.isRead ? Colors.white : const Color(0xFFF0F7FF),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: item.isRead ? AppColors.border : AppColors.secondary.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: item.isRead ? const Color(0xFFF1F5F9) : AppColors.secondarySoft,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                item.type == 'approval'
                                    ? Icons.assignment_turned_in_outlined
                                    : (item.type == 'reminder'
                                        ? Icons.alarm_outlined
                                        : Icons.info_outline),
                                size: 18,
                                color: item.isRead ? AppColors.textMuted : AppColors.secondary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.message,
                                    style: AppTextStyles.bodySmall,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    item.time,
                                    style: AppTextStyles.caption,
                                  ),
                                ],
                              ),
                            ),
                            if (!item.isRead)
                              IconButton(
                                icon: const Icon(Icons.check, size: 18, color: AppColors.secondary),
                                onPressed: () => notifService.markAsRead(item.id),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

