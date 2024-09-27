import 'package:flutter/material.dart';

import 'package:intl/intl.dart';

extension DateTimeExtension on DateTime {
  int get firstMillisecondEpoch {
    final currentDay = DateTime(year, month, day);
    return currentDay.millisecondsSinceEpoch;
  }

  String get formatDateHM => DateFormat("hh:mm").format(this);
  String get formatDateDDMMYYYHHMM =>
      DateFormat("dd MMM, yyyy hh:mm").format(this);
  String get formatDateDDMMYYY => DateFormat("dd MMM, yyyy").format(this);
}

extension XTimeExtension on String? {
  TimeOfDay toTime() {
    if ((this ?? "").isNotEmpty) {
      final value = this ?? "";

      final splitString = value.split(" ");
      const addHours = 12;
      final h = int.parse(splitString.first.split(":").first);
      final m = int.parse(splitString.first.split(":").last);

      if (splitString.last == "PM") {
        return TimeOfDay(hour: h + addHours, minute: m);
      } else {
        return TimeOfDay(hour: h, minute: m);
      }
    } else {
      return TimeOfDay.now();
    }
  }

  String toMax([int l = 30]) {
    return (this?.length ?? 0) > l
        ? "${this?.substring(0, l) ?? ""}..."
        : this ?? "";
  }

  String toNewLine([int l = 30]) {
    if (this == null || l <= 0) return this ?? "";

    StringBuffer result = StringBuffer();
    int currentIndex = 0;

    var value = this ?? "";
    while (currentIndex < value.length) {
      if (currentIndex + l < value.length) {
        int nextSpaceIndex = value.indexOf(' ', currentIndex + l);
        if (nextSpaceIndex != -1 && nextSpaceIndex < currentIndex + 2 * l) {
          result.write(value.substring(currentIndex, nextSpaceIndex));
          currentIndex = nextSpaceIndex + 1;
        } else {
          result.write(value.substring(currentIndex, currentIndex + l));
          currentIndex += l;
        }
        result.write('\n');
      } else {
        result.write(value.substring(currentIndex));
        currentIndex += l;
      }
    }

    return result.toString();
  }
}

extension MapIndex<E> on List<E> {
  List<dynamic> mapIndexed(dynamic Function(E element, int index) f) {
    return asMap()
        .map((index, element) => MapEntry(index, f(element, index)))
        .values
        .toList();
  }
}

extension StringCasingExtension on String {
  String toCapitalized() =>
      length > 0 ? '${this[0].toUpperCase()}${substring(1).toLowerCase()}' : '';
  String toTitleCase() => replaceAll("_", " ")
      .replaceAll(RegExp(' +'), ' ')
      .split(' ')
      .map((str) => str.toCapitalized())
      .join(' ');
}
