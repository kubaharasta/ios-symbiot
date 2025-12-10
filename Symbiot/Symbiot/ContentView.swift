//
//  ContentView.swift
//  Symbiot
//
//  Created by Jakub Harašta on 10.12.2025.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "teddybear")
                .imageScale(.large)
                .foregroundStyle(.tint)
            
            Text("Symbiot")
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
