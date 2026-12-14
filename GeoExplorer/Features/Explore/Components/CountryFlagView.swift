//
//  CountryFlagView.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 14/12/26.
//

import SwiftUI

struct CountryFlagView: View {
    
    // properties
    
    let countryCode: String?
    
    // computed properties
    
    private var flagEmoji:String {
        guard let countryCode,
                countryCode.count == 2,
                countryCode.allSatisfy({ $0.isASCII && $0.isLetter })
                else { return "🌎"}
        let base: UInt32 = 127397
        
        let scalars = countryCode
            .uppercased()
            .unicodeScalars
            .compactMap { UnicodeScalar(base + $0.value) }
        
        guard scalars.count == 2 else {
            return "🌎"
        }
        
        return String(String.UnicodeScalarView(scalars))
    }
    
    var body: some View {
        Text(flagEmoji)
            .font(.system(size: 30))
            .frame(width: 48, height: 48)
            .background(
                Color.secondary.opacity(0.08),
                in: RoundedRectangle(cornerRadius: 12)
            )
    }
}


#Preview{
    CountryFlagView(countryCode: "ES")
    
}
