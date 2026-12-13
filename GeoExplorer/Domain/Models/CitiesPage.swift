//
//  CitiesPage.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 13/12/26.
//

import Foundation

struct CitiesPage {
    let cities: [City]
    let currentOffset: Int
    let totalCount: Int
    let nextOffset: Int?
    let previousOffset: Int?
}
