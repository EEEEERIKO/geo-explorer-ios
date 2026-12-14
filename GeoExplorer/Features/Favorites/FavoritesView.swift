//
//  FavoritesView.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 14/12/26.
//

import SwiftUI

struct FavoritesView: View {
    
    
    var body: some View {
        
        NavigationStack {
            ContentUnavailableView(
                "No favorites yet",
                systemImage: "heart",
                description: Text("Your favorite cities will appear here.")
            )
            .navigationTitle("Favorites")
        }
        
        
    }
}
