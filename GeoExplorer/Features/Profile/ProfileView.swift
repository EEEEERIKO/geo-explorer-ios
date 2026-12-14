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
            ContentUnavailableView(
                "Your profile",
                systemImage: "person.crop.circle",
                description: Text("Your profile information will apear here")
            )
            .navigationTitle("Profile")
        }
    }
}
