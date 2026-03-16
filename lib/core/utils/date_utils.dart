import 'dart:developer';

import 'package:intl/intl.dart';

class DateUtils {
  static final _formatter = DateFormat('yyyy-MM-dd');

  // DateTime → "1996-07-26"
  static String toApiFormat(DateTime date) {
    return _formatter.format(date);
  }

  // "1996-07-26" → DateTime
  static DateTime fromApiFormat(String date) {
    return _formatter.parse(date);
  }

  // static String formatChatTime(DateTime time) {
  //   log("time" + time.toString());
  //   final localTime = time.toLocal();
  //   log("localtime" + localTime.toString());

  //   final now = DateTime.now();
  //   log("localtime" + now.toString());

  //   if (now.year == localTime.year &&
  //       now.month == localTime.month &&
  //       now.day == localTime.day) {
  //     return DateFormat('hh:mm a').format(localTime);
  //   }

  //   if (now.difference(localTime).inDays == 1) {
  //     return "Yesterday";
  //   }

  //   if (now.difference(localTime).inDays < 7) {
  //     return DateFormat('EEEE').format(localTime);
  //   }

  //   var last = DateFormat('dd MMM yyyy').format(localTime);

  //   log(last.toString());
  //   return last;
  // }

  static String formatChatTime(DateTime utcTime) {
    final local = utcTime.toLocal();
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);
    final msgDay = DateTime(local.year, local.month, local.day);

    final dayDiff = today.difference(msgDay).inDays;

    // Logs
    log("---------- CHAT TIME DEBUG ----------");
    log("UTC Time       : $utcTime");
    log("Local Time     : $local");
    log("Now            : $now");
    log("Today Date     : $today");
    log("Message Date   : $msgDay");
    log("Day Difference : $dayDiff");

    String result;

    if (dayDiff == 0) {
      result = DateFormat('hh:mm a').format(local);
    } else if (dayDiff == 1) {
      result = "Yesterday";
    } else if (dayDiff < 7) {
      result = DateFormat('EEEE').format(local);
    } else {
      result = DateFormat('dd MMM yyyy').format(local);
    }

    log("Formatted Time : $result");
    log("------------------------------------");

    return result;
  }
  // static String formatChatTime(DateTime utcTime) {
  //   final local = utcTime.toLocal();
  //   final now = DateTime.now();

  //   if (now.year == local.year &&
  //       now.month == local.month &&
  //       now.day == local.day) {
  //     return DateFormat('hh:mm a').format(local);
  //   }

  //   if (now.difference(local).inDays == 1) {
  //     return "Yesterday";
  //   }

  //   if (now.difference(local).inDays < 7) {
  //     return DateFormat('EEEE').format(local);
  //   }

  //   return DateFormat('dd MMM yyyy').format(local);
  // }
}
