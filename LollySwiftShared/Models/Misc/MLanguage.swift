//
//  MLanguage.swift
//  LollySwiftShared
//
//  Created by zhaowei on 2014/11/07.
//  Copyright (c) 2014年 趙 偉. All rights reserved.
//

import Foundation

@objcMembers
class MLanguages: HasRecords, @unchecked Sendable {
    typealias RecordType = MLanguage
    dynamic var records = [MLanguage]()
}

@objcMembers
class MLanguage: NSObject, Codable, @unchecked Sendable {
    dynamic var id = 0
    dynamic var langname = ""

    override var description: String { langname }

    enum CodingKeys : String, CodingKey {
        case id
        case langname = "name"
    }

    static func getData() async -> [MLanguage] {
        // SQL: SELECT * FROM languages WHERE id<>0
        let url = "\(CommonApi.urlAPI)languages?filter=id,neq,0"
        return await RestApi.getRecords(MLanguages.self, url: url)
    }
}
