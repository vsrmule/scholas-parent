import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:scholas/model/student/student_response.dart';
import 'package:scholas/res/communication_list_item.dart';
import 'package:scholas/utils/animation_utils.dart';
import 'package:scholas/viewModel/communication_view_model.dart';

import '../model/communication/communication_response.dart';

class CommunicationView extends StatefulWidget {
  const CommunicationView({super.key});

  @override
  CommunicationState createState() => CommunicationState();
}

class CommunicationState extends State<CommunicationView> {
  late CommunicationViewModel viewModel;
  bool _isSpinnerInitialized = false;

  @override
  void initState() {
    super.initState();

    // Initialize the view model
    viewModel = Provider.of<CommunicationViewModel>(context, listen: false);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await viewModel.initData();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Consumer<CommunicationViewModel>(
        builder: (context, model, _) {
          return Column(
            children: [
              Stack(
                children: [
                  // Background SVG
                  SizedBox(
                    width: double.infinity,
                    height: 150,
                    child: SvgPicture.asset(
                      'assets/toolbarbg.svg',
                      fit: BoxFit.fill,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 40), // space for status bar
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.arrow_back,
                                    color: Colors.white,
                                  ),
                                  onPressed: () => Navigator.pop(context),
                                ),
                                const Text(
                                  'Communication',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            // Student dropdown
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                color: Colors.white,
                              ),
                              child: DropdownButton<StudentList>(
                                value: model.selectedStudent,
                                underline: const SizedBox(),
                                isDense: true,
                                items: model.studentsList.map((item) {
                                  return DropdownMenuItem<StudentList>(
                                    value: item,
                                    child: Text(
                                      "${item.studentFirstName} (${item.className.toString().replaceAll("Class", "")}-${item.sectionName})",
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (!_isSpinnerInitialized) {
                                    _isSpinnerInitialized = true;
                                    return; // Ignore first trigger
                                  }
                                  model.setSelectedStudent(val);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Overlap effect: Calendar slightly overlaps background
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 0).copyWith(top: 16),

                          // Card properties
                          child: _buildClassTeacherCard(model.classTeacher!),

                      ),
                    ],
                  ),
                ],
              ),

              // Main content
              Expanded(
                child: model.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : model.errorMessage != null
                        ? Center(child: Text(model.errorMessage!))
                        : _buildCommunicationContent(model),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCommunicationContent(CommunicationViewModel model) {
    final ScrollController scrollController = ScrollController();

    return ScrollAnimationController(
      scrollController: scrollController,
      child: SingleChildScrollView(
        controller: scrollController,
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (model.classTeacher != null) ...[
              // Add your class teacher card widget here if needed
            ],

            // Subject Title
            AnimationUtils.fadeSlideIn(
              Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0.0),
                child: Text(
                  'Subject',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
              ),
              duration: const Duration(milliseconds: 600),
            ),

            // List of Subject Teachers
            AnimationLimiter(
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 0.0), // zero top padding
                itemCount: model.communicationList.length,
                itemBuilder: (context, index) {
                  final teacher = model.communicationList[index];
                  if (teacher.isClassTeacher == "Yes") return const SizedBox.shrink();

                  return AnimationConfiguration.staggeredList(
                    position: index,
                    duration: const Duration(milliseconds: 500),
                    child: SlideAnimation(
                      verticalOffset: 50.0,
                      child: FadeInAnimation(
                        child: CommunicationListItem(teacher: teacher),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildClassTeacherCard(CommunicationResponse teacher) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Class Teacher Label

        // Class Teacher Card
        Card(
          elevation: 2.0,
          margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 3.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5.0),
          ),
          color: Colors.white, // Explicitly set white background
          child: Stack(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Blue vertical line for class teacher
                  Container(
                    width: 3,
                    height: 30,
                    color: Colors.blue.shade700, // Consistent blue color
                  ),

                  // Teacher avatar
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue.shade100,
                      ),
                      // child: ClipOval(
                      //   child: teacher.userName != null && teacher.userName!.isNotEmpty
                      //       ?
                      //   SvgPicture.asset(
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
                      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            teacher.subjectName ?? 'No subject',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            teacher.userName ?? 'Unknown',
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                              color: Colors.black,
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
        ),
      ],
    );
  }


}
