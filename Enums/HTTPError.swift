//
//  HTTPError.swift
//  Pack and Plan
//
//  Created by Henry Wittke on 26.11.24.
//

import SwiftUI

enum HTTPError: LocalizedError {
    case invalidResponse
    case statusCode(Int)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Ungültige Antwort vom Server."
        case .statusCode(let code):
            return "HTTP-Fehler: \(code)"
        }
    }
}
