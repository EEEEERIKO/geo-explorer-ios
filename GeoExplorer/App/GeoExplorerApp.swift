//
//  GeoExplorerApp.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 11/12/26.
//

import SwiftUI

@main
struct GeoExplorerApp: App {
    
    private let dependencies = AppDependencies()
    
    var body: some Scene {
        WindowGroup {
            ExploreView(
                viewModel: dependencies.makeExploreViewModel()
            )
        }
    }
}
