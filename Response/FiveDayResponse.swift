//
//  FiveDayResponse.swift
//  Pack and Plan
//
//  Created by Henry Wittke on 26.11.24.
//

import Foundation

struct FiveDayForecastResponse: Decodable {
    struct Forecast: Decodable {
        struct Main: Decodable {
            let temp: Double
        }
        struct Weather: Decodable {
            let main: String
            let description: String
            let icon: String
        }
        let main: Main
        let weather: [Weather]
        let dt_txt: String
    }
    let list: [Forecast]
}
