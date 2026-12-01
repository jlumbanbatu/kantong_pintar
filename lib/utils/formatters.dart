import 'dart:math';
import 'package:flutter/material.dart';

class AppFormatters {
  static String formatRupiah(double amount) {
    final isNegative = amount < 0;
    final intVal = amount.abs().round();
    final str = intVal.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }
    return '${isNegative ? '-' : ''}Rp ${buffer.toString()}';
  }

  static String formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString();
    return '$d/$m/$y';
  }

  static String generateUuid() {
    final rand = Random();
    String hex(int len) => List.generate(
          len,
          (_) => rand.nextInt(16).toRadixString(16),
        ).join();
    return '${hex(8)}-${hex(4)}-4${hex(3)}-a${hex(3)}-${hex(12)}';
  }

  static IconData iconFromName(String iconName) {
    switch (iconName) {
      case 'restaurant':
        return Icons.restaurant;
      case 'directions_bus':
        return Icons.directions_bus;
      case 'wifi':
        return Icons.wifi;
      case 'menu_book':
        return Icons.menu_book;
      case 'groups':
        return Icons.groups;
      case 'shopping_bag':
        return Icons.shopping_bag;
      case 'home':
        return Icons.home;
      case 'savings':
        return Icons.savings;
      default:
        return Icons.category;
    }
  }
}
