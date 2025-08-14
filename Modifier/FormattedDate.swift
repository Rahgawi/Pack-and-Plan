//
//  FormattedDate.swift
//  Pack and Plan
//
//  Created by Henry Wittke on 26.11.24.
//

import SwiftUI

func formattedDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateStyle = .medium
    formatter.timeStyle = .none
    return formatter.string(from: date)
}
