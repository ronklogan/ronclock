//
//  UserDefault.swift
//  RonClock
//
//  Created by Logan, Ron on 9/22/20.
//

import Foundation


@propertyWrapper
struct UserDefault<T> {
    let key: String
    let defaultValue: T;
    
    init(_ key: String, defaultValue: T) {
        self.key = key
        self.defaultValue = defaultValue
    }
    
    var wrappedValue: T {
        get {
            return UserDefaults.standard.object(forKey: self.key) as? T ?? self.defaultValue
        }
        mutating set {
            UserDefaults.standard.set(newValue, forKey: self.key)
        }
    }
}
