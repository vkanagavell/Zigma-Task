import 'package:flutter/cupertino.dart';

class Utils {
  static Future<bool?> showconfirmDialog({
    required BuildContext context,
    String? title,
    required String message,
    String positiveText = "Yes",
    String negativeText = "No",
  }) {
    return showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title ?? ""),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () {
              Navigator.of(context).pop(false);
            },
            child: Text(
              negativeText,
              style: TextStyle(color: CupertinoColors.activeBlue),
            ),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () async {
              Navigator.of(context).pop(true);
            },
            child: Text(
              positiveText,
              style: TextStyle(color: CupertinoColors.destructiveRed),
            ),
          ),
        ],
      ),
    );
  }
  static void back(BuildContext context) {
    Navigator.of(context).pop(false);
  }

}