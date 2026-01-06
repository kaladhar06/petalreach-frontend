//
//  CustomTextField.swift
//  PetalReach
//
//  Created by SAIL on 31/12/25.
//

import SwiftUI

struct CustomTextField: View {

    let placeholder: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default

    var body: some View {
        TextField(placeholder, text: $text)
            .keyboardType(keyboard)
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(10)
    }
}
