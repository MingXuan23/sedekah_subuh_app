import 'package:flutter/cupertino.dart';

Future<String?> showDermaActionSheet(
    BuildContext context, List<String> options) async {
  return await showCupertinoModalPopup<String>(
    context: context,
    builder: (BuildContext context) => CupertinoActionSheet(
      actions: options
          .map(
            (text) => CupertinoActionSheetAction(
              isDestructiveAction: false,
              onPressed: () {
                Navigator.pop(context, text);
              },
              child: Text(
                text,
                style: TextStyle(
                    color: text == 'Derma Tanpa Nama'
                        ? const Color.fromARGB(255, 255, 95, 95)
                        : null,
                    fontSize: 18,
                    fontWeight: FontWeight.w500),
              ),
            ),
          )
          .toList(),
      // cancelButton: CupertinoActionSheetAction(
      //   child: Text('Cancel'),
      //   isDefaultAction: true,
      //   onPressed: () {
      //     Navigator.pop(context, null); // Return null for cancel action
      //   },
      // ),
    ),
  );
}
