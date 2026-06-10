class WeatherService {
  Future<Map<String, dynamic>> getWeather(String city) async {
    // Mocking weather API response based on city name for some variety
    await Future.delayed(const Duration(milliseconds: 500));
    int temp = 20 + (city.length % 15);
    String condition = city.length % 2 == 0 ? 'Sunny' : 'Cloudy';
    return {
      'temp': temp,
      'condition': condition,
      'humidity': 60,
    };
  }
}
