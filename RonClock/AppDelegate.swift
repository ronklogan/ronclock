//
//  AppDelegate.swift
//  RonClock
//
//  Created by Logan, Ron on 9/21/20.
//

import Cocoa
import SwiftUI

struct DefaultNames {
    let positionLeftName: String
    let positionBottomName: String
    let percentWidthName: String
    let percentHeightName: String
    let scaleFactorName: String
}

extension String {
    static let single = DefaultNames(
        positionLeftName: "position_left",
        positionBottomName: "position_bottom",
        percentWidthName: "percent_width",
        percentHeightName: "percent_height",
        scaleFactorName: "scale_factor"
    )
    static let multi = DefaultNames(
        positionLeftName: "position_left_multi",
        positionBottomName: "position_bottom_multi",
        percentWidthName: "percent_width_multi",
        percentHeightName: "percent_height_multi",
        scaleFactorName: "scale_factor_multi"
    )

    static let format24HourName = "format_24_hour"
}

enum ScreenSize {
    case unknown
    case large
    case small
}

@NSApplicationMain
class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {

    var window: NSWindow!
    var scaleFactor: CGFloat = 1
    var timer: Timer?
    var targetSize = CGSize.zero
    var screenCount: Int = 0
    var screenSize = ScreenSize.unknown

    let aspectRatio: CGFloat = 4.29
    let targetHeight: CGFloat = 100

    @IBOutlet weak var menu12Hour: NSMenuItem!
    @IBOutlet weak var menu24Hour: NSMenuItem!
 
    func applicationDidFinishLaunching(_ aNotification: Notification) {
        
        // save initial screen count
        self.screenCount = NSScreen.screens.count
        scaleFactor = getDefaultScaleFactor(forMultiScreen: screenCount > 1)
        
        // set initial target size
        setTargetSize()
        
        // Create the SwiftUI view that provides the window contents.
        let contentView = ContentView()

        // Create the window and set the content view.
        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: targetSize.width, height: targetSize.height),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false)
        
        window.contentView = NSHostingView(rootView: contentView)
        window.isReleasedWhenClosed = false
        window.makeKeyAndOrderFront(nil)
        
        window.level = .floating
        window.isMovableByWindowBackground = true
        window.isOpaque = false
        window.backgroundColor = NSColor.clear
        window.titleVisibility = .hidden
        window.delegate = self
        
        let use24Hour = UserDefaults.standard.bool(forKey: .format24HourName)
        menu24Hour.state = use24Hour ? .on : .off
        menu12Hour.state = use24Hour ? .off : .on
        
        setInitialFrame(isMultiScreen: screenCount > 1, animate: false)
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        urls.forEach {
            handleUrl(url: $0)
        }
    }
    
    func applicationDidChangeScreenParameters(_ notification: Notification) {
//        let oldScreenCount = self.screenCount
        let newScreenCount = NSScreen.screens.count
//        let isNowMultiScreen = newScreenCount > 1
        self.screenCount = newScreenCount

        if newScreenCount == 1 {
            // only a single screen - reset size and position to the default single-screen values
            // (most-likely going from multi- to single-screen, but maybe also resetting single-screen's resolution?)
            scaleFactor = getDefaultScaleFactor(forMultiScreen: false)
            setTargetSize()
            setInitialFrame(isMultiScreen: false, animate: true)
        }
        else {
            // now multiscreen - just reset, which sets the position to the bottom/left of the rightmost screen, and scales to match the appropriate resolution
            // TODO: this doesn't take into account user preference. Always forces bottm-left of rightmost screen!!!
            reset()
        }
        
//        if newScreenCount == oldScreenCount || (newScreenCount > 1 && oldScreenCount > 1) {
//            // if the count hasn't changed OR if the before and after counts are both multiscreen, then just make sure the clock is still visible because we'll be using the same saved set of position settings (single or multiple screens)
//            let positionNames = newScreenCount > 1 ? String.multi : String.single
//            let frame = checkVisibility(suggestion: window.frame, defaultsNames: positionNames)
//            if !frame.equalTo(window.frame) {
//                NSLog("Changed Screen Parameters results in new frame")
//                window.setFrame(frame, display: false, animate: true)
//            }
//        }
//        else {
//            // number of screens has changed from single to multiple or from multiple to single; reinitialize with a different saved position based on whether it's now single or multiple monitors
//            scaleFactor = getDefaultScaleFactor(forMultiScreen: isNowMultiScreen)
//            setTargetSize()
//            setInitialFrame(isMultiScreen: isNowMultiScreen, animate: true)
//        }
      }

    func windowDidMove(_ notification: Notification) {
        if let window = notification.object as? NSWindow {
            if let timer = self.timer {
                timer.invalidate()
            }
            
            self.timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: false) { _ in
                self.savePosition(of: window)
            }
        }
    }

    func windowDidChangeScreen(_ notification: Notification) {
        if let window = notification.object as? NSWindow, let screen = window.screen {
            NSLog("Chnged to screen height: \(screen.frame.height)");
        }
    }
    
    func setInitialFrame(isMultiScreen: Bool, animate: Bool) {
        let positionNames = isMultiScreen ? String.multi : String.single

        // get the last known position of the clock
        let left = CGFloat(UserDefaults.standard.float(forKey: positionNames.positionLeftName))
        let bottom = CGFloat(UserDefaults.standard.float(forKey: positionNames.positionBottomName))
        let frame = checkVisibility(suggestion: NSRect(x: left, y: bottom, width: targetSize.width, height: targetSize.height), defaultsNames: positionNames)
        
        // set the frame to the position and the target size (no animation)
        window.setFrame(frame, display: true, animate: animate)
    }
    
    func checkVisibility(suggestion: NSRect, defaultsNames: DefaultNames) -> NSRect {
        guard (NSScreen.screens.first { $0.frame.intersects(suggestion) }) == nil else { return suggestion }
        
        // does not interesect any screen frames!
        let percentWidth = CGFloat(UserDefaults.standard.float(forKey: defaultsNames.percentWidthName))
        let percentHeight = CGFloat(UserDefaults.standard.float(forKey: defaultsNames.percentHeightName))
        
        // main has the keyboard focus; the first one has the menu bar
        let screenFrame = (NSScreen.main ?? NSScreen.screens[0]).frame
        let newOrigin = CGPoint(x: screenFrame.minX + screenFrame.width * percentWidth, y: screenFrame.minY + screenFrame.height * percentHeight)
        return NSRect(origin: newOrigin, size: suggestion.size)
    }

    func handleUrl(url: URL) {
        let command = url.host ?? String(url.pathComponents.first { $0.count > 0 } ?? "")
        switch command {
        case "reset": reset()
        case "bottom": bottom()
        case "center": center()
        case "small": small(animate: true)
        case "large": large(animate: true)
        case "quit", "exit": NSApplication.shared.terminate(self)
        case let value where value.starts(with: "12"): select12Hour(self)
        case let value where value.starts(with: "24"): select24Hour(self)
        default: break
        }
    }

    @IBAction func select12Hour(_ sender: Any) {
        use24HourFormat(false)
    }
    
    @IBAction func select24Hour(_ sender: Any) {
        use24HourFormat(true)
    }
    
    func use24HourFormat(_ flag: Bool) {
        UserDefaults.standard.set(flag, forKey: .format24HourName)

        // send notification to change to 24-hour
        NotificationCenter.default.post(name: .Set24HourFormat, object: flag)

        menu24Hour.state = flag ? .on : .off
        menu12Hour.state = flag ? .off : .on
    }
    
    func reset() {
        guard let screen = rightmostScreen() else { return }
        
        if screen.frame.height < 2000 {
            small(animate: false)
        }
        else {
            large(animate: false)
        }

        let x = screen.frame.minX
        let y = screen.frame.minY
        window.setFrame(NSRect(x: x, y: y, width: targetSize.width, height: targetSize.height), display: true, animate: true)
    }

    func bottom() {
        guard let screen = rightmostScreen() else { return }
        
        let x = screen.frame.minX
        let y = screen.frame.minY
        window.setFrame(NSRect(x: x, y: y, width: window.frame.width, height: window.frame.height), display: true, animate: true)
    }

    func center() {
        guard let screen = window.screen else {
            window.center()
            return
        }
        
        let x = screen.frame.minX + (screen.frame.width - window.frame.width) / 2
        let y = screen.frame.minY + (screen.frame.height - window.frame.height) / 2
        window.setFrame(NSRect(x: x, y: y, width: window.frame.width, height: window.frame.height), display: true, animate: true)
    }

    func small(animate: Bool) {
        changeScaleFactor(scaleFactor: 0.5, animate: animate)
   }
    
    func large(animate: Bool) {
        changeScaleFactor(scaleFactor: 1, animate: animate)
    }
    
    func getDefaultScaleFactor(forMultiScreen: Bool) -> CGFloat {
        let defaultNames = forMultiScreen ? String.multi : String.single
        let scaleFactor = CGFloat(UserDefaults.standard.float(forKey: defaultNames.scaleFactorName))
        
        // do not let the scale factor be negative or less than 10%
        return scaleFactor < 0.1 ? 1 : scaleFactor
    }

    func changeScaleFactor(scaleFactor: CGFloat, animate: Bool) {
        let defaultNames = NSScreen.screens.count > 1 ? String.multi : String.single
        UserDefaults.standard.set(scaleFactor, forKey: defaultNames.scaleFactorName)
        
        self.scaleFactor = scaleFactor
        setTargetSize()
        
        if animate {
            window.setFrame(NSRect(x: window.frame.origin.x, y: window.frame.origin.y, width: targetSize.width, height: targetSize.height), display: true, animate: true)
        }
    }
    
    func setTargetSize() {
        let height = targetHeight * scaleFactor
        targetSize = CGSize(width: height * aspectRatio, height: height)
    }
    
    func savePosition(of window: NSWindow) {
        let windowOrigin = window.frame.origin
        let positionNames = NSScreen.screens.count > 1 ? String.multi : String.single

        UserDefaults.standard.set(windowOrigin.x, forKey: positionNames.positionLeftName)
        UserDefaults.standard.set(windowOrigin.y, forKey: positionNames.positionBottomName)

        if let screen = window.screen {
            let screenFrame = screen.frame
            let screenSize = screenFrame.size
            
            let percent = CGSize(width: (windowOrigin.x - screenFrame.minX) / screenSize.width, height: (windowOrigin.y - screenFrame.minY) / screenSize.height)
            UserDefaults.standard.set(percent.width, forKey: positionNames.percentWidthName)
            UserDefaults.standard.set(percent.height, forKey: positionNames.percentHeightName)
        }
    }
    
    func rightmostScreen() -> NSScreen? {
        return NSScreen.screens.max { return $0.frame.minX < $1.frame.minX }
    }
}

