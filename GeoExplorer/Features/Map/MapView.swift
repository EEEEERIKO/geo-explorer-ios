//
//  MapView.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 14/12/26.
//

import SwiftUI

struct MapView: View {
    
    var body: some View {
        
        NavigationStack {
            ContentUnavailableView(
                "Explore the world",
                systemImage: "map",
                description: Text("Discover cities on the map")
            )
            .navigationTitle("Map")
        }
        
    }
}
