import 'package:flutter/material.dart';

BuildContext? dialogContext;
Future<void> showLoadingWidget(BuildContext context) async {
  // Show the dialog with the loading widget
  // Declare a context for the dialog
  showDialog(
    context: context,
    barrierDismissible: false, // Prevent closing the dialog by tapping outside
    builder: (BuildContext context) {
      dialogContext = context; // Assign the dialog context
      return const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(height: 8),
            CircularProgressIndicator(), // Loading indicator
            SizedBox(height: 20),
            Text("Loading..."), // Optional loading message
          ],
        ),
      );
    },
  );
}

void endLoadingWidget() {
  try {
    if (dialogContext != null) {
      Navigator.of(dialogContext!).pop();
    }
  } catch (e) {}
}

Future<void> showPrimMessageDialog(
    BuildContext context, String title, String text) async {
  return await showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

Future<bool> showPrimConfirmationDialog(
    BuildContext context, String title, String text) async {
  return await showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('OK'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Tidak'),
        ),
      ],
    ),
  );
}
