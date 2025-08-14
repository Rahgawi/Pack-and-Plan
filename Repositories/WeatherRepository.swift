//
//  WeatherRepository.swift
//  Pack and Plan
//
//  Created by Henry Wittke on 26.11.24.
//

import Foundation

class WeatherRepository {
    private let apiKey = "813e26a6e4cdb141eff8bbabcf1d8346"
    // Geocoding API: Ort -> Koordinaten
    func fetchCoordinates(for city: String) async throws -> (latitude: Double, longitude: Double) {
        let urlString = "https://api.openweathermap.org/geo/1.0/direct?q=\(city)&limit=1&appid=\(apiKey)"
        guard let url = URL(string: urlString) else {
            throw HTTPError.invalidResponse
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
            throw HTTPError.statusCode(httpResponse.statusCode)
        }
        
        let responseDecoded = try JSONDecoder().decode([GeocodingResponse].self, from: data)
        guard let firstResult = responseDecoded.first else {
            throw HTTPError.invalidResponse
        }
        
        return (latitude: firstResult.lat, longitude: firstResult.lon)
    }
    // Wetter-API: Koordinaten -> Wetterdaten
    func fetchWeather(latitude: Double, longitude: Double) async throws -> WeatherResponse {
        let urlString = "https://api.openweathermap.org/data/2.5/weather?lat=\(latitude)&lon=\(longitude)&appid=\(apiKey)&units=metric&lang=de"
        guard let url = URL(string: urlString) else {
            throw HTTPError.invalidResponse
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
            throw HTTPError.statusCode(httpResponse.statusCode)
        }
        
        return try JSONDecoder().decode(WeatherResponse.self, from: data)
    }
    
    func fetchFiveDayForecast(latitude: Double, longitude: Double) async throws -> [FiveDayForecastResponse.Forecast] {
        let urlString = "https://api.openweathermap.org/data/2.5/forecast?lat=\(latitude)&lon=\(longitude)&appid=\(apiKey)&units=metric&lang=de"
        guard let url = URL(string: urlString) else {
            throw HTTPError.invalidResponse
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
            throw HTTPError.statusCode(httpResponse.statusCode)
        }
        
        let responseDecoded = try JSONDecoder().decode(FiveDayForecastResponse.self, from: data)
        return responseDecoded.list
    }
}
