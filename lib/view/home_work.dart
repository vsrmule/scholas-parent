import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:scholas/model/student/student_response.dart';
import 'package:scholas/utils/animation_utils.dart';
import 'package:table_calendar/table_calendar.dart';
import '../res/home_work_card.dart';
import '../viewModel/home_work_view_model.dart';

class HomeWorkScreen extends StatelessWidget {
  const HomeWorkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          HomeworkViewModel()
            ..getStudentList(), // this will auto runs initData()
      builder: (context, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: Consumer<HomeworkViewModel>(
            builder: (context, viewModel, _) {
              final ScrollController scrollController = ScrollController();

              return viewModel.getLoaderStatus
                  ? Center(child: CircularProgressIndicator(color: Colors.blue))
                  : ScrollAnimationController(
                      scrollController: scrollController,
                      child: SingleChildScrollView(
                        controller: scrollController,
                        physics: const BouncingScrollPhysics(),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: MediaQuery.of(context).size.height,
                          ),
                          child: Column(
                            children: [
                              // Header with background and first card
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  // Background image
                                  SizedBox(
                                    width: double.infinity,
                                    height: 180,
                                    // Make this tall enough to hold app bar + calendar overlap
                                    child: SvgPicture.asset(
                                      'assets/toolbarbg.svg',
                                      fit: BoxFit.cover,
                                    ),
                                  ),

                                  // Main Column content
                                  Column(
                                    children: [
                                      const SizedBox(height: 40),
                                      // spacing for status bar

                                      // App bar row
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  IconButton(
                                                    icon: const Icon(
                                                      Icons.arrow_back,
                                                      color: Colors.white,
                                                    ),
                                                    onPressed: () =>
                                                        Navigator.pop(context),
                                                  ),
                                                  const Text(
                                                    'Homework',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(width: 2),
                                            Expanded(
                                              child: Theme(
                                                data: Theme.of(context).copyWith(
                                                  canvasColor: Colors.white, // 👈 dropdown background color
                                                ),
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                                  decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(30),
                                                    color: Colors.white,
                                                  ),
                                                  child: DropdownButton<StudentList>(
                                                    value: viewModel.selectedStudent,
                                                    underline: const SizedBox(),
                                                    isDense: true,
                                                    isExpanded: true,
                                                    items: viewModel.studentsList.map((item) {
                                                      return DropdownMenuItem<StudentList>(
                                                        value: item,
                                                        child: SizedBox(
                                                          width: double.infinity,
                                                          child: Text(
                                                            "${item.studentFirstName} (${item.className.toString().replaceAll("Class", "")}-${item.sectionName})",
                                                            style: const TextStyle(
                                                              fontSize: 12,
                                                            ),
                                                            softWrap: true,
                                                            maxLines: 1,
                                                            overflow: TextOverflow.visible,
                                                          ),
                                                        ),
                                                      );
                                                    }).toList(),
                                                    onChanged: (val) =>
                                                        viewModel.setSelectedStudent(val ?? StudentList()),
                                                  ),
                                                ),
                                              ),
                                            ),

                                          ],
                                        ),
                                      ),

                                      // Overlap effect: Calendar slightly overlaps background
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(top: 8),
                            child: Card(
                              elevation: 3.0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.0),
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(8), // 👈 reduced from 16 → 8
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: TableCalendar(
                                  firstDay: DateTime(DateTime.now().year - 1, 6, 1),
                                  lastDay: DateTime(DateTime.now().year + 1, 5, 31),
                                  focusedDay: viewModel.getFocusedDay,
                                  calendarFormat: viewModel.calendarFormat,

                                  // 👇 Reduce calendar height
                                  rowHeight: 38,        // was 45 → shrink rows
                                  daysOfWeekHeight: 16, // was 16

                                  shouldFillViewport: false,
                                  sixWeekMonthsEnforced: false,

                                  headerStyle: const HeaderStyle(
                                    titleTextStyle: TextStyle(
                                      fontSize: 12, // smaller title
                                      fontWeight: FontWeight.bold,
                                    ),
                                    formatButtonVisible: false,
                                    titleCentered: true,
                                    headerPadding: EdgeInsets.symmetric(vertical: 2), // reduced
                                    headerMargin: EdgeInsets.only(bottom: 2),         // reduced
                                  ),

                                  calendarStyle: const CalendarStyle(
                                    outsideDaysVisible: false,
                                    isTodayHighlighted: true,
                                  ),

                                  selectedDayPredicate: (day) =>
                                      isSameDay(viewModel.getSelectedDay, day),

                                  onDaySelected: (selectedDay, focusedDay) {
                                    viewModel.selectDay(selectedDay, focusedDay);
                                  },

                                  onPageChanged: (date) => viewModel.changePage(date),
                                ),
                              ),
                            ),
                          ),
                          ],
                                  ),
                                ],
                              ),

                              const SizedBox(height: 20),

                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Subjects',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (viewModel.homeworks.isNotEmpty)
                                      Text(
                                        '${viewModel.homeworks.length} subjects',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 8),

                              if (viewModel.homeworks.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: Card(
                                    elevation: 4.0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.0),
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: AnimationLimiter(
                                        child: ListView.builder(
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          itemCount: viewModel.homeworks.length,
                                          itemBuilder: (_, index) {
                                            final hw =
                                                viewModel.homeworks[index];
                                            return AnimationConfiguration.staggeredList(
                                              position: index,
                                              duration: const Duration(
                                                milliseconds: 500,
                                              ),
                                              child: SlideAnimation(
                                                verticalOffset: 50.0,
                                                child: FadeInAnimation(
                                                  child: HomeworkCard(
                                                    homework: hw,
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                              if (viewModel.homeworks.isEmpty)
                                SizedBox(
                                  height: 300,
                                  // or use MediaQuery for dynamic height if needed
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.assignment_outlined,
                                          size: 48,
                                          color: Colors.grey[400],
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          'No homework for this day',
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
            },
          ),
        );
      },
    );
  }
}
