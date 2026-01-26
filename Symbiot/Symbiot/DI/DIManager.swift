//
//  DIManager.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import Foundation
import Combine

final class DIContainer: ObservableObject {
    typealias Resolver = () -> Any

    private var resolvers = [String: Resolver]()
    private var cache = [String: Any]()
    private var shouldCache = Set<String>()

    static let shared = DIContainer()

    init() {
        registerDependencies()
    }

    func register<T, R>(_ type: T.Type, cached: Bool = false, service: @escaping () -> R) {
        let key = String(reflecting: type)
        resolvers[key] = service
        
        if cached {
            shouldCache.insert(key)
        }
    }

    func resolve<T>() -> T {
        let key = String(reflecting: T.self)

        // Check cache first
        if let cachedService = cache[key] as? T {
            print("Resolving cached instance of \(T.self).")
            return cachedService
        }

        // Create instance from resolver
        if let resolver = resolvers[key] {
            if let service = resolver() as? T {
                // Cache if this service is marked as cached
                if shouldCache.contains(key) {
                    cache[key] = service
                    print("Resolving and caching new instance of \(T.self).")
                } else {
                    print("Resolving new instance of \(T.self).")
                }
                return service
            }
        }

        fatalError("\(key) has not been registered.")
    }
}

extension DIContainer {
    func registerDependencies() {
        register(DataManaging.self, cached: true) {
            CoreDataManager()
        }
        
        #if os(iOS)
        register(NotificationManaging.self, cached: true) {
            NotificationManager.shared
        }
        register(HapticManaging.self, cached: true) {
            HapticManager()
        }
        register(WatchConnecting.self, cached: true) {
            WatchConnector(dataManager: DIContainer.shared.resolve())
        }
        #endif

        #if os(watchOS)
        register(PhoneConnecting.self, cached: true) {
            PhoneConnector(dataManager: DIContainer.shared.resolve())
        }
        #endif
    }
}
