//
//  GeocodingResponse.swift
//  Pack and Plan
//
//  Created by Henry Wittke on 26.11.24.
//

import Foundation

struct GeocodingResponse: Decodable {
    let name: String
    let lat: Double
    let lon: Double
}
    
    struct WeatherResponse: Decodable {
        struct Main: Decodable {
            let temp: Double
        }
        struct Weather: Decodable {
            let description: String
            let icon: String
        }
        
        let main: Main
        let weather: [Weather]
    }

