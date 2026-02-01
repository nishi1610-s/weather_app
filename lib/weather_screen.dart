import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:weather_app/Additional_forecast_Items.dart';
import 'package:weather_app/hourly_forecast_items.dart';
import 'package:weather_app/secrets.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late Future<Map<String, dynamic>> weatherFuture;

  @override
  void initState() {
    super.initState();
    weatherFuture = fetchWeatherData();
  }

  Future<Map<String, dynamic>> fetchWeatherData() async {
    final response = await http.get(
      Uri.parse(
        'https://api.openweathermap.org/data/2.5/forecast?q=Lucknow,IN&units=metric&appid=$openWeatherAPIKey',
      ),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to load weather data");
    }

    final data = jsonDecode(response.body);

    if (data['cod'] != '200') {
      throw Exception(data['message']);
    }

    return data;
  }

  /// 🌤 Weather Icon Logic (Day & Night)
  IconData getWeatherIcon(String sky, DateTime time) {
    final hour = time.hour;
    final isNight = hour >= 18 || hour < 6;

    if (isNight) {
      return Icons.nightlight_round;
    }

    switch (sky) {
      case 'Clouds':
        return Icons.cloud;
      case 'Rain':
        return Icons.umbrella;
      case 'Clear':
        return Icons.sunny;
      case 'Snow':
        return Icons.ac_unit;
      default:
        return Icons.cloud;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Weather App",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                weatherFuture = fetchWeatherData();
              });
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: weatherFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(fontSize: 18),
              ),
            );
          }

          final data = snapshot.data!;
          final current = data['list'][0];

          final currentTemp = current['main']['temp'];
          final currentSky = current['weather'][0]['main'];
          final currentTime = DateTime.parse(current['dt_txt']);

          final humidity = current['main']['humidity'];
          final windSpeed = current['wind']['speed'];
          final pressure = current['main']['pressure'];
          final tempMax = current['main']['temp_max'];
          final visibility = current['visibility'];
          final seaLevel = current['main']['sea_level'];

          return SingleChildScrollView(
            // ✅ WEB FIX
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 🌡 CURRENT WEATHER CARD
                  SizedBox(
                    width: double.infinity,
                    child: Card(
                      elevation: 15,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                Text(
                                  '${currentTemp.toStringAsFixed(1)} °C',
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Icon(
                                  getWeatherIcon(currentSky, currentTime),
                                  size: 65,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  currentSky,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// ⏰ HOURLY FORECAST
                  const Text(
                    'Weather Forecast',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 15),

                  SizedBox(
                    height: 120,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: 10,
                      itemBuilder: (context, index) {
                        final hourly = data['list'][index + 1];
                        final sky = hourly['weather'][0]['main'];
                        final time = DateTime.parse(hourly['dt_txt']);

                        return HourlyForecastItems(
                          time: DateFormat.j().format(time),
                          temp: '${hourly['main']['temp'].toStringAsFixed(0)}°',
                          icon: getWeatherIcon(sky, time),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// ℹ ADDITIONAL INFORMATION
                  const Text(
                    'Additional Information ',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 15),

                  /// ✅ WEB-SAFE RESPONSIVE LAYOUT
                  Wrap(
                    alignment: WrapAlignment.spaceAround,
                    spacing: 20,
                    runSpacing: 20,
                    children: [
                      Addtional_Forecast_Item(
                        icon: Icons.water_drop,
                        label: 'Humidity',
                        value: '$humidity%',
                      ),
                      Addtional_Forecast_Item(
                        icon: Icons.air,
                        label: 'Wind Speed',
                        value: '$windSpeed m/s',
                      ),
                      Addtional_Forecast_Item(
                        icon: Icons.thermostat,
                        label: 'Max Temp',
                        value: '${tempMax.toStringAsFixed(1)} °C',
                      ),
                      Addtional_Forecast_Item(
                        icon: Icons.beach_access,
                        label: 'Pressure',
                        value: '$pressure hPa',
                      ),
                      Addtional_Forecast_Item(
                        icon: Icons.visibility,
                        label: 'Visibility',
                        value: '${(visibility / 1000).toStringAsFixed(1)} km',
                      ),
                      Addtional_Forecast_Item(
                        icon: Icons.water_rounded,
                        label: 'Sea Level',
                        value: '$seaLevel m',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
