//
//  MPattern.swift
//  LollySwiftShared
//
//  Created by 趙偉 on 2016/07/07.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation

@objcMembers
class MPatterns: HasRecords, @unchecked Sendable {
    typealias RecordType = MPattern
    dynamic var records = [MPattern]()
}

@objcMembers
class MPattern: NSObject, Codable, @unchecked Sendable {
    dynamic var id = 0
    dynamic var langid = 0
    dynamic var pattern = ""
    dynamic var tags = ""
    dynamic var title = ""
    dynamic var url = ""

    static func getDataByLang(_ langid: Int) async -> [MPattern] {
        // SQL: SELECT * FROM patterns WHERE langid=?
        let url = "\(CommonApi.urlAPI)patterns?filter=langid,eq,\(langid)&order=pattern"
        return await RestApi.getRecords(MPatterns.self, url: url)
    }
}
