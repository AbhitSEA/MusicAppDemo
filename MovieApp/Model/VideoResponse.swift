//
//  VideoResponse.swift
//  MovieApp
//
//  Created by Abhit on 26/11/25.
//

import Foundation


struct VideoResponse: Decodable {
    let id: Int
    let results: [Video]
}

struct Video: Decodable {
    let name: String
    let key: String
    let site: String
    let size: Int
    let type: String  
    let official: Bool?
}



