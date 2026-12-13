//
//  APIResponse.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 13/12/26.
//

struct APIResponse<T: Decodable>: Decodable {
    let data: T
    let links: [PaginationLink]?
    let metadata: PaginationMetadata?
    
}


struct PaginationLink: Decodable {
    let rel: String
    let href: String
}


struct PaginationMetadata: Decodable {
    let currentOffset: Int
    let totalCount: Int
}
