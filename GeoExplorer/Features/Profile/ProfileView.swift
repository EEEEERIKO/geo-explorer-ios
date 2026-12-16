//
//  ProfileView.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 14/12/26.
//

import SwiftUI

struct ProfileView: View {
    var body: some View {
        NavigationStack {
            ScrollView(.vertical) {
                VStack(spacing: 0) {
                    ProfileHeroView()
                        

                   JourneyTimelineView()
                        .padding(.horizontal, 45)
                        

                    InterestGridView()
                        .padding(.horizontal, 45)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}

#Preview {
    ProfileView()
}
