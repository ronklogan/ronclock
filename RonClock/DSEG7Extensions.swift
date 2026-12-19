//
//  Extensions.swift
//  RonClock
//
//  Created by Ron Logan on 9/28/20.
//

import SwiftUI

struct DSEG7FontModifier: ViewModifier {
    
    @State var size: CGFloat = 100

    func body(content: Content) -> some View {
        content
            .font(Font.custom("DSEG7 Classic Bold Italic", size: size).bold().italic())
    }
}

extension View {
    public func dseg7Font(size: CGFloat) -> some View {
        self.modifier(DSEG7FontModifier(size: size))
    }
}
