//
//  ReiseDetailViewModel.swift
//  Pack and Plan
//
//  Created by Henry Wittke on 26.11.24.
//

import Foundation
import SwiftData

@MainActor
class ReiseDetailViewModel: ObservableObject {
    @Published var temperature: String = "-"
    @Published var description: String = "-"
    @Published var errorMessage: String?
    @Published var weatherIconURL: URL?
    @Published var weatherTrend: String = "-"
    @Published var dailySummary: [(date: String, avg: Int, min: Int, max: Int)] = []
    
    private let weatherRepository = WeatherRepository()
    private var context: ModelContext?
    private var reise: Reise
    
    init(reise: Reise, context: ModelContext?) {
        self.reise = reise
        self.context = context
    }
    
    func loadWeather(for city: String) async {
        do {
            let coordinates = try await weatherRepository.fetchCoordinates(for: city)
            let forecastData = try await weatherRepository.fetchFiveDayForecast(latitude: coordinates.latitude, longitude: coordinates.longitude)
            
            let summary = summarizeForecastByDay(forecast: forecastData)
            DispatchQueue.main.async {
                self.dailySummary = summary.map {
                    (date: $0.key, avg: Int($0.value.avg.rounded()), min: Int($0.value.min.rounded()), max: Int($0.value.max.rounded()))
                }
                self.weatherTrend = self.calculateWeatherTrend(forecast: forecastData)
                
                if let currentWeather = forecastData.first {
                    self.temperature = "\(Int(currentWeather.main.temp.rounded()))°C"
                    self.description = currentWeather.weather.first?.description.capitalized ?? "-"
                    if let iconCode = currentWeather.weather.first?.icon {
                        self.weatherIconURL = URL(string: "https://openweathermap.org/img/wn/\(iconCode)@2x.png")
                    }
                }
            }
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Fehler beim Laden der Wetterdaten."
            }
        }
    }
    
    private func summarizeForecastByDay(forecast: [FiveDayForecastResponse.Forecast]) -> [String: (avg: Double, min: Double, max: Double)] {
        let grouped = Dictionary(grouping: forecast) { forecast in
            String(forecast.dt_txt.split(separator: " ")[0])
        }
        return grouped.mapValues { forecasts in
            let temps = forecasts.map { $0.main.temp }
            return (avg: temps.reduce(0, +) / Double(temps.count), min: temps.min() ?? 0, max: temps.max() ?? 0)
        }
    }
    
    private func calculateWeatherTrend(forecast: [FiveDayForecastResponse.Forecast]) -> String {
        let descriptions = forecast.map { $0.weather.first?.main ?? "" }
        if descriptions.contains("Rain") {
            return descriptions.allSatisfy({ $0 == "Rain" }) ? "Bleibt regnerisch" : "Verbessert sich"
        }
        return descriptions.contains("Clear") ? "Bleibt sonnig" : "Stabil"
    }
}
