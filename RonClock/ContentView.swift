//
//  ContentView.swift
//  RonClock
//
//  Created by Logan, Ron on 9/21/20.
//

import SwiftUI

struct ContentView: View {
    
    @State var hour24 = UserDefaults.standard.bool(forKey: "format_24_hour")
    @State var time = "--:---"
    @State var showColon = true
    
    private let MASK = "88:888"
    private let FORMAT_12_COLON = "hh:mma"
    private let FORMAT_12_NO_COLON = "hh mma"
    private let FORMAT_24_COLON = "HH:mm!"
    private let FORMAT_24_NO_COLON = "HH mm!"

    private let set24HourFormat = NotificationCenter.default.publisher(for: .Set24HourFormat)
    
    private var timeFormat: String {
        return hour24
            ? showColon ? FORMAT_24_COLON : FORMAT_24_NO_COLON
            : showColon ? FORMAT_12_COLON : FORMAT_12_NO_COLON
    }
    
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Text(MASK)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .scaledToFill()
                    .background(Color.clear)
                    .font(sizedFont(size: geo.size.height))
                    .foregroundColor(Color(.sRGB, red: 0.5, green: 0.5, blue: 0.5, opacity: 0.2))

                Text(time)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .scaledToFill()
                    .background(Color.clear)
                    .font(sizedFont(size: geo.size.height))
                    .foregroundColor(Color(.sRGB, red: 0.5, green: 0.5, blue: 0.5, opacity: 0.9))
                    .onReceive(timer) { input in
                        self.setTimeString(date: input)
                        self.showColon.toggle()
                    }
                    .onReceive(set24HourFormat) { notification in
                        let use24Hour = notification.object as? Bool ?? false
                        
                        self.hour24 = use24Hour
                        self.setTimeString(date: Date())
                    }
            }
        }
    }
    
    private func sizedFont(size: CGFloat) -> Font {
        return Font.custom("DSEG7 Classic Bold Italic", size: size).bold().italic()
    }

    private func setTimeString(date: Date) {
        let formatter = DateFormatter()
        formatter.dateFormat = timeFormat
        
        let text = formatter.string(from: date)
        time = hour24 ? text : trim12Hour(text: text)
    }
    
    private func trim12Hour(text: String) -> String {
        // get rid of the trailing "M" from AM/PM tag
        // TODO: this won't work if a different language doesn't use a two-letter AM/PM tag!!!!
        var trimmed = text.dropLast()
        
        // if the first number is a zero, replace with an empty-segment placeholder
        if trimmed.starts(with: "0") {
            trimmed = "!" + trimmed.dropFirst()
        }
        
        return String(trimmed)
    }
}


struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
