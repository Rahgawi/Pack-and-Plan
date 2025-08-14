//
//  CheckBoxToggle.swift
//  Pack and Plan
//
//  Created by Henry Wittke on 26.11.24.
//

import SwiftUI

struct CheckboxToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
        Image(systemName: configuration.isOn ? "checkmark.square" : "square")
            .onTapGesture {
                configuration.isOn.toggle()
            }
            configuration.label
        }
    }
}
