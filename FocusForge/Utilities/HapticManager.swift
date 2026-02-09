//
//  HapticManager.swift
//  FocusForge
//
//  Created by EDRIK BENO on 09/02/26.
//

import UIKit

/// A utility class to safely handle haptic feedback, with proper error handling for simulator environments
enum HapticManager {
    
    /// Triggers an impact haptic feedback
    /// - Parameter style: The style of the impact (light, medium, heavy, soft, rigid)
    static func impact(style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        // Only attempt haptics on actual devices
        #if targetEnvironment(simulator)
        // Silently skip haptics in simulator to avoid console spam
        return
        #else
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
        #endif
    }
    
    /// Triggers a notification haptic feedback
    /// - Parameter type: The notification type (success, warning, error)
    static func notification(type: UINotificationFeedbackGenerator.FeedbackType) {
        // Only attempt haptics on actual devices
        #if targetEnvironment(simulator)
        // Silently skip haptics in simulator to avoid console spam
        return
        #else
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(type)
        #endif
    }
    
    /// Triggers a selection haptic feedback (light tap)
    static func selection() {
        // Only attempt haptics on actual devices
        #if targetEnvironment(simulator)
        // Silently skip haptics in simulator to avoid console spam
        return
        #else
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
        #endif
    }
}
