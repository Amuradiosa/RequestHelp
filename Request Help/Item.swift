//
//  Item.swift
//  Request Help
//
//  Created by Ahmad Murad on 30/11/2026.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
