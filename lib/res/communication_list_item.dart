import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:scholas/model/communication/communication_response.dart';

class CommunicationListItem extends StatelessWidget {
  final CommunicationResponse teacher;

  const CommunicationListItem({
    Key? key,
    required this.teacher,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Generate a color based on the teacher's ID or name
    final Color lineColor = _getColorForTeacher(teacher);

    return Card(
      elevation: 2.0,
      margin: const EdgeInsets.symmetric(vertical: 3.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5.0),
      ),
      color: Colors.white, // Explicitly set white background
      child: Stack(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Colored vertical line
              Container(
                width: 3,
                height: 30,
                color: lineColor,
              ),

              // Teacher avatar
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey.shade200,
                  ),
                  // child: ClipOval(
                  //   child: teacher.userName != null && teacher.userName!.isNotEmpty
                  //       ? SvgPicture.asset(
                  //           'assets/chater.svg',
                  //           fit: BoxFit.cover,
                  //         )
                  //       : Center(
                  //           child: Text(
                  //             _getInitials(teacher.userName ?? ''),
                  //             style: const TextStyle(
                  //               color: Colors.blue,
                  //               fontWeight: FontWeight.bold,
                  //               fontSize: 12,
                  //             ),
                  //           ),
                  //         ),
                  // ),
                ),
              ),

              // Teacher details
              Expanded(
                child: Padding(
                  padding:EdgeInsets.symmetric(vertical: 16, horizontal: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        teacher.userName ?? 'No subject',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        teacher.subjectName ?? 'Unknown',
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                          color: Colors.black,
                        ),
                      ),

                      // Hidden attachment section (can be shown conditionally)
                      Visibility(
                        visible: false, // Set to true when needed
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.attachment,
                                  size: 14,
                                  color: Colors.black,
                                ),
                                const SizedBox(width: 5),
                                const Text(
                                  'Download Attachment',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Chat icon on the right
          Positioned(
            right: 10,
            top: 0,
            bottom: 0,
            child: Center(
              child: IconButton(
                icon: SvgPicture.asset(
                  'assets/chater.svg',
                  width: 28,
                  height: 28,
                ),
                onPressed: () {
                  // Handle chat action
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Generate a unique color based on the teacher's information
  Color _getColorForTeacher(CommunicationResponse teacher) {
    // Use the teacher's ID or name to generate a consistent color
    final int hash = teacher.userid?.hashCode ??
                    teacher.userName?.hashCode ??
                    teacher.subjectName?.hashCode ??
                    0;

    // List of colors to choose from
    final List<Color> colors = [
      Colors.green,      // Default green
      Colors.blue,       // Blue
      Colors.purple,     // Purple
      Colors.orange,     // Orange
      Colors.teal,       // Teal
      Colors.indigo,     // Indigo
      Colors.pink,       // Pink
      Colors.amber.shade800, // Dark amber
      Colors.deepPurple, // Deep purple
      Colors.lightBlue,  // Light blue
    ];

    // Use the hash to select a color from the list
    return colors[hash.abs() % colors.length];
  }
}
