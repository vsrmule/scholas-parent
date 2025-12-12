import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:scholas/res/validation_alert.dart';

class LeaveRequestDialog extends StatefulWidget {
  final void Function(String selectedDate, String reason)? onSubmit;

  const LeaveRequestDialog({super.key, this.onSubmit});

  @override
  LeaveRequestDialogState createState() => LeaveRequestDialogState();
}

class LeaveRequestDialogState extends State<LeaveRequestDialog> {
  TextEditingController dateController = TextEditingController();
  TextEditingController reasonController = TextEditingController();

  Future<void> _pickDate() async {
    DateTime now = DateTime.now();
    DateTime oneMonthLater = now.add(Duration(days: 30));

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: oneMonthLater,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light(), // Light theme for date picker
          child: child!,
        );
      },
    );

    if (picked != null) {
      dateController.text = "${picked.day}/${picked.month}/${picked.year}";
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoAlertDialog(
      title: Text(
        'Leave Request',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: Column(
        children: [
          SizedBox(height: 16),
          CupertinoTextField(
            controller: dateController,
            placeholder: 'Select Date',
            readOnly: true,
            onTap: _pickDate,
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          ),
          SizedBox(height: 12),
          CupertinoTextField(
            controller: reasonController,
            placeholder: 'Enter Reason',
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          ),
          SizedBox(height: 16),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: CupertinoButton(
            color: Colors.blue, // Red for CANCEL
            borderRadius: BorderRadius.circular(8),
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'SUBMIT',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: () {
              if (dateController.text.trim().isNotEmpty &&
                  reasonController.text.trim().isNotEmpty) {
                Navigator.of(context).pop();
                widget.onSubmit!(
                  dateController.text.trim(),
                  reasonController.text.trim(),
                );
              } else if (dateController.text.trim().isEmpty) {
                ValidationIoSAlert().showAlert(
                  context,
                  description: "Please select leave date",
                );
              } else if (reasonController.text.trim().isEmpty) {
                ValidationIoSAlert().showAlert(
                  context,
                  description: "Please enter reason",
                );
              }
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: CupertinoButton(
            color: Colors.red, // Red for CANCEL
            borderRadius: BorderRadius.circular(8),
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'CANCEL',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ),
      ],
    );
  }
}
