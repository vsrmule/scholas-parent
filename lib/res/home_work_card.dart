import 'package:flutter/material.dart';

import '../model/home_work_response_model.dart';

class HomeworkCard extends StatelessWidget {
  final HomeWorkResponse homework;
  final VoidCallback? onDownload;
  final VoidCallback? onCommentTap;

  const HomeworkCard({
    super.key,
    required this.homework,
    this.onDownload,
    this.onCommentTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Card(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        homework.subjectName ?? "",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        homework.homeworkDetails ?? "",
                        style: const TextStyle(fontSize: 14),
                      ),
                      if ((homework.attachments ?? "").isNotEmpty) ...[
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: onDownload,
                          child: Row(
                            children: const [
                              Icon(Icons.remove_red_eye_outlined, size: 18),
                              SizedBox(width: 6),
                              Text(
                                'Download Attachment',
                                style: TextStyle(
                                  decoration: TextDecoration.underline,
                                  color: Colors.blue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: onCommentTap,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.blue.withValues(alpha: 0.1),
                    ),
                    child: const Icon(
                      Icons.chat_bubble_outline,
                      color: Colors.blue,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
