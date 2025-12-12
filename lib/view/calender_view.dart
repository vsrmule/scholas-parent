import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:scholas/model/event/event_response.dart';
import 'package:scholas/model/student/student_response.dart';
import 'package:scholas/res/event_list_item.dart';
import 'package:scholas/utils/animation_utils.dart';
import 'package:scholas/viewModel/event_view_model.dart';
import 'package:table_calendar/table_calendar.dart';

import '../res/secure_storage.dart';

class CalenderView extends StatefulWidget {
  const CalenderView({super.key});

  @override
  CalenderState createState() => CalenderState();
}

class CalenderState extends State<CalenderView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> examss = ["All Events","Current Month"];
  // Tab widths will be calculated dynamically based on text size
  late EventViewModel eventViewModel;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: examss.length, vsync: this);
    _tabController.addListener(() {

    });

    // Initialize the view model
    eventViewModel = Provider.of<EventViewModel>(context, listen: false);

    WidgetsBinding.instance.addPostFrameCallback((t) async {
      await eventViewModel.initialize();
    });
  }


  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Build the calendar widget
  Widget _buildCalendar(EventViewModel model) {
    return AnimationUtils.fadeSlideIn(
      Card(
        elevation: 4.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: TableCalendar(
            firstDay: DateTime(DateTime.now().year - 1, 6, 1),
            lastDay: DateTime(DateTime.now().year + 1, 5, 31),
            focusedDay: model.focusedDay,
            calendarFormat: model.calendarFormat,
            availableCalendarFormats: const {
              CalendarFormat.month: 'Month',
            },
            rowHeight: 45.0,
            daysOfWeekHeight: 16.0,
            shouldFillViewport: false,
            sixWeekMonthsEnforced: false,
            headerStyle: const HeaderStyle(
              titleTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              formatButtonVisible: false,
              titleCentered: true,
              headerPadding: EdgeInsets.symmetric(vertical: 4.0),
              headerMargin: EdgeInsets.only(bottom: 4.0),
            ),
            calendarStyle: const CalendarStyle(
              outsideDaysVisible: false,
              isTodayHighlighted: true,
            ),
            selectedDayPredicate: (day) => isSameDay(model.selectedDay, day),
            onDaySelected: model.onDaySelected,
            onPageChanged: model.onPageChanged,
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, date, events) {
                if (model.hasEventOn(date)) {
                  return _buildDayCell(date, Colors.green);
                }
                return const SizedBox();
              },
            ),
          ),
        ),
      ),
      duration: const Duration(milliseconds: 600),
      beginOffset: const Offset(0, 30),
    );
  }

  // Build a marker for a day with an event
  Widget _buildDayCell(DateTime date, Color color) {
    return Positioned(
      bottom: 1,
      child: Container(
        height: 6,
        width: 6,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
      ),
    );
  }

  // Build the events tab content
  Widget _buildEventsTab(List<EventResponse> events, EventViewModel model) {
    return Column(
      children: [
        Expanded(
          child: events.isEmpty
              ? AnimationUtils.fadeIn(
                  const Center(child: Text('No events found')),
                  duration: const Duration(milliseconds: 500),
                )
              : AnimationLimiter(
                  child: ListView.builder(
                    itemCount: events.length,
                    itemBuilder: (context, index) {
                      return AnimationConfiguration.staggeredList(
                        position: index,
                        duration: const Duration(milliseconds: 500),
                        child: SlideAnimation(
                          verticalOffset: 50.0,
                          child: FadeInAnimation(
                            child: EventListItem(event: events[index]),
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Consumer<EventViewModel>(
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
                                  'Calender',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            // Dummy dropdown (customize if needed)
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
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),),
                                  );
                                }).toList(),
                                onChanged: (val) => model.setSelectedStudent(val),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 5),
                      // TabBar
                      TabBar(
                        controller: _tabController,
                        isScrollable: true,
                        labelColor: Colors.white,
                        unselectedLabelColor: Colors.white,
                        indicator: UnderlineTabIndicator(
                          borderSide: BorderSide(color: Colors.white, width: 3),
                        ),
                        indicatorSize: TabBarIndicatorSize.tab,
                        tabs:
                        examss.map((exams) {
                          return Container(
                            // Width based on content instead of fixed width
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 5.0),
                              child: Text(
                                exams.toUpperCase(),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                        physics: BouncingScrollPhysics(),
                        dividerColor: Colors.transparent,

                        // labelPadding: EdgeInsets.symmetric(
                        //   horizontal: 16, // Increased horizontal padding for better spacing
                        //   vertical: 2,
                        // ),
                      ),

                    ],
                  ),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // All Events Tab
                    _buildEventsTab(model.allEvents, model),
                    // Current Month Tab
                    _buildEventsTab(model.currentMonthEvents, model),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
