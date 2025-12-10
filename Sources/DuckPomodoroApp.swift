import SwiftUI
import AppKit

// Helper for loading resources from either the Main Bundle (Standalone App) or Module Bundle (SPM)
struct ResourceManager {
    static func path(forResource name: String, ofType type: String) -> String? {
        // Try Bundle.main first (Standard .app structure)
        if let path = Bundle.main.path(forResource: name, ofType: type) {
            return path
        }
        // Fallback to Bundle.module (SPM / Dev)
        return Bundle.module.path(forResource: name, ofType: type)
    }
    
    static func url(forResource name: String, withExtension ext: String) -> URL? {
        if let url = Bundle.main.url(forResource: name, withExtension: ext) {
            return url
        }
        return Bundle.module.url(forResource: name, withExtension: ext)
    }
}

@main
struct DuckPomodoroApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var window: NSWindow!
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Create Status Bar Item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem?.button {
            // Load custom icon
            if let iconPath = ResourceManager.path(forResource: "icon", ofType: "png"),
               let image = NSImage(contentsOfFile: iconPath) {
                // Resize preserving aspect ratio
                let ratio = image.size.width / image.size.height
                let newHeight: CGFloat = 22
                let newWidth = newHeight * ratio
                image.size = NSSize(width: newWidth, height: newHeight)
                
                // Manually tint white to ensure visibility without relying on Template mode (which was losing detail)
                image.lockFocus()
                NSColor.white.set()
                let rect = NSRect(origin: .zero, size: image.size)
                rect.fill(using: .sourceAtop)
                image.unlockFocus()
                
                image.isTemplate = false
                button.image = image
            } else {
                 button.image = NSImage(systemSymbolName: "bird", accessibilityDescription: "Duck Pomodoro")
            }

            button.action = #selector(mouseClickHandler)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }
        
        // Create the Main Window
        let contentView = ContentView()
            .frame(width: 300, height: 300)
            .background(Color.clear)
            
        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 300, height: 300),
            styleMask: [.borderless, .fullSizeContentView], // Frameless
            backing: .buffered,
            defer: false
        )
        
        // Window Configuration
        window.isOpaque = false
        window.backgroundColor = .clear
        window.level = .floating // Always on top
        window.center()
        window.contentView = NSHostingView(rootView: contentView)
        window.isMovableByWindowBackground = true // Allow dragging
        
        // Hide initiall as per "when clicked... it should show"
        // But user also said "start automatically", usually implies visible?
        // Let's show it by default on launch so they know it worked.
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    
    @objc func mouseClickHandler(_ sender: NSStatusBarButton) {
        let event = NSApp.currentEvent!
        
        if event.type == .rightMouseUp {
            // Show Context Menu
            let menu = NSMenu()
            menu.addItem(NSMenuItem(title: "Quit Duck Pomodoro", action: #selector(quitApp), keyEquivalent: "q"))
            statusItem?.menu = menu
            statusItem?.button?.performClick(nil) // Trigger menu
            statusItem?.menu = nil // specific workaround to show menu only on right click
        } else {
            // Left Click: Toggle Window
            if window.isVisible {
                window.orderOut(nil)
            } else {
                window.makeKeyAndOrderFront(nil)
                NSApp.activate(ignoringOtherApps: true)
            }
        }
    }
    
    @objc func quitApp() {
        NSApp.terminate(nil)
    }
}
