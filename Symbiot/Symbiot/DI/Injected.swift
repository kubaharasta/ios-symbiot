//
//  Injected.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

@propertyWrapper
struct Injected<T> {
    let wrappedValue: T

    init() {
        wrappedValue = DIContainer.shared.resolve()
    }
}
