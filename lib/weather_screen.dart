import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  //Variables to hold weather data
  String city = '';
  String temperature = '';
  String feelslike = '';
  String windspeed = '';
  String visibility = '';
  String pressure = '';
  String uvIndex = '';
  String description = '';
  String icon = '';
  String localTime = '';

  bool isLoading = false; // Circular progress indicator er jonno, Mane jotokhon isloading call hoyni totokhon loading thakbe

  //Controller for city input in TextField
  TextEditingController cityController = TextEditingController();
  
  //API details
  final String apiKey = '291e2d051e624ed488974910240410';
  //base URL for API call
  final String baseUrl = 'http://api.weatherapi.com/v1/current.json';

  //Method to fetch weather data
  Future<void> fetchWeather() async {

    setState(() {
      isLoading = true;
    }); // API call er age loading true kore dilam

    final url = '$baseUrl?key=$apiKey&q=$city';
    final response = await http.get(Uri.parse(url), headers: {
      'Content-Type': 'application/json',
    });

    setState(() {
      isLoading = false;
    }); // API call er por loading false kore dilam

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        temperature = 'Temperature: ${data['current']['temp_c']} °C';
        feelslike = 'Feels Like: ${data['current']['feelslike_c']} °C';
        windspeed = 'Wind Speed: ${data['current']['wind_kph']} kph';
        visibility = 'Visibility: ${data['current']['vis_km']} km';
        pressure = 'Pressure: ${data['current']['pressure_mb']} mb';
        uvIndex = 'UV Index: ${data['current']['uv']}';
        description = 'Description: ${data['current']['condition']['text']}';
        icon = data['current']['condition']['icon'];
        localTime = data['location']['localtime'];
      });
    } else {
      throw Exception('Failed to load weather data');
    }
  }

  //Build method to create UI MAIN PART OF THE SCREEN
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.lightBlue[50],
      appBar: AppBar(title: const Text('Weather Screen', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),), backgroundColor: const Color.fromARGB(136, 138, 30, 220), centerTitle: true,),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: cityController,
              decoration: InputDecoration(
                labelText: 'Enter City Name',   
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18.0),
                  borderSide: BorderSide(
                    color: const Color.fromARGB(136, 138, 30, 220),
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.0),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(116, 137, 30, 220),
              ),
              onPressed: () {
                setState(() {
                  city = cityController.text;
                });
                fetchWeather();
              },
              child: isLoading? SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
              : 
              Text('Get Weather', style: TextStyle(color: Colors.white)),
            ),
            SizedBox(height: 16.0),
            

              Text(temperature, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),),
              Text(feelslike, style: TextStyle(fontSize: 16)),
              Text(windspeed, style: TextStyle(fontSize: 16)),
              Text(visibility, style: TextStyle(fontSize: 16)),
              Text(pressure, style: TextStyle(fontSize: 16)),
              Text(uvIndex, style: TextStyle(fontSize: 16)),
              Text(description, style: TextStyle(fontSize: 16)),
              Image.network('http:$icon'),
              Text('Local Time: $localTime', style: TextStyle(fontSize: 16)),
            ],
          ),
      ),
    );
  }
}
