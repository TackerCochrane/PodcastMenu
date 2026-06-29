//
//  AppDelegate.swift
//  PodcastMenu
//
//  Created by Guilherme Rambo on 10/05/16.
//  Copyright © 2016 Guilherme Rambo. All rights reserved.
//

import Cocoa

import Sparkle

@NSApplicationMain
class AppDelegate: NSObject, NSApplicationDelegate {

    let updaterController = SPUStandardUpdaterController(startingUpdater: true, updaterDelegate: nil, userDriverDelegate: nil)
    
    fileprivate var statusItem: NSStatusItem!
    fileprivate lazy var popoverController = StatusPopoverController()
    fileprivate var vuController: VUController!

    func applicationWillFinishLaunching(_ notification: Notification) {
        UserDefaults.standard.register(defaults: ["NSApplicationCrashOnExceptions": true])
        
        registerURLHandler()
    }
    
    func applicationDidFinishLaunching(_ aNotification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.image = NSImage(named: "podcast")!
        statusItem.target = self
        statusItem.action = #selector(statusItemAction(_:))
        statusItem.highlightMode = true
        statusItem.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])

        vuController = VUController(statusItem: statusItem)
        popoverController.webAppController.loudnessDelegate = vuController
        
        perform(#selector(statusItemAction(_:)), with: statusItem.button, afterDelay: 0.5)
        
        NSUserNotificationCenter.default.delegate = self
    }
    
    @objc fileprivate func statusItemAction(_ sender: NSStatusBarButton) {
        // Right-click (or control-click) shows a small context menu; left-click opens the player popover.
        if let event = NSApp.currentEvent,
           event.type == .rightMouseUp || event.modifierFlags.contains(.control) {
            let location = NSPoint(x: 0, y: sender.bounds.height + 5)
            statusMenu.popUp(positioning: nil, at: location, in: sender)
        } else {
            popoverController.showPopoverFromStatusItemButton(sender)
        }
    }

    fileprivate lazy var statusMenu: NSMenu = {
        let menu = NSMenu()
        let quitItem = NSMenuItem(title: "Quit PodcastMenu", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        quitItem.target = NSApp
        menu.addItem(quitItem)
        return menu
    }()

    fileprivate func registerURLHandler() {
        NSAppleEventManager.shared().setEventHandler(self, andSelector: #selector(handleURLEvent(_:replyEvent:)), forEventClass: UInt32(kInternetEventClass), andEventID: UInt32(kAEGetURL))
    }
    
    @objc fileprivate func handleURLEvent(_ event: NSAppleEventDescriptor!, replyEvent: NSAppleEventDescriptor!) {
        guard let urlString = event.paramDescriptor(forKeyword: UInt32(keyDirectObject))?.stringValue else { return }
        guard let URL = URL(string: urlString) else { return }
        guard statusItem?.button != nil else { return }
        
        statusItemAction(statusItem.button!)
        
        popoverController.webAppController.openURL(URL)
    }

}

extension AppDelegate: NSUserNotificationCenterDelegate {
    
    func userNotificationCenter(_ center: NSUserNotificationCenter, shouldPresent notification: NSUserNotification) -> Bool {
        return true
    }
    
    func userNotificationCenter(_ center: NSUserNotificationCenter, didActivate notification: NSUserNotification) {
        guard statusItem?.button != nil else { return }
        popoverController.showPopoverFromStatusItemButton(statusItem.button!)
        center.removeDeliveredNotification(notification)
    }
}
