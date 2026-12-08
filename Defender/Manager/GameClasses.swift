//
//  GameClasses.swift
//  Defender
//
//  Created by Jonathan French on 6.12.26.
//

import Foundation
import SwiftUI

class ServiceLocator {
    static let shared = ServiceLocator()
    private init() {}
    
    private var services: [String: AnyObject] = [:]
    
    func register<T>(service: T) {
        let key = "\(T.self)"
        services[key] = service as AnyObject
    }
    
    func resolve<T>() -> T? {
        let key = "\(T.self)"
        return services[key] as? T
    }
}


