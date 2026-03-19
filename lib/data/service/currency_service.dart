import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CurrencyService {
  // Базовая валюта приложения (в которой хранятся данные в БД/Mock)
  static const String baseCurrency = 'RUB';

  Future<Map<String, double>> fetchRates() async {
  print('--- Начинаю загрузку курсов ---');
  try {
    final url = Uri.parse('https://api.frankfurter.app/latest?from=RUB');
    print('Запрос по адресу: $url');

    final response = await http.get(url);
    print('Статус ответа: ${response.statusCode}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final rates = Map<String, double>.from(data['rates']);
      print('Курсы успешно получены: $rates');
      return rates;
    } else {
      print('Ошибка сервера: ${response.body}');
    }
  } catch (e) {
    // Если упало тут — значит проблема с интернетом или библиотекой http
    print('КРИТИЧЕСКАЯ ОШИБКА: $e');
  }
  return {};
}
}