//
//  MVoice.swift
//  LollySwiftShared
//
//  Created by zhaowei on 2019/03/09.
//  Copyright (c) 2019年 趙 偉. All rights reserved.
//

import Foundation

@objcMembers
class MVoices: HasRecords, @unchecked Sendable {
    typealias RecordType = MVoice
    dynamic var records = [MVoice]()
}

@objcMembers
class MVoice: NSObject, Codable, @unchecked Sendable {
    dynamic var id = 0
    dynamic var langid = 0
    dynamic var voicetypeid = 0
    dynamic var voicelang: String? = nil
    dynamic var voicename = ""

    enum CodingKeys : String, CodingKey {
        case id
        case langid
        case voicetypeid
        case voicelang
        case voicename
    }

    override var description: String { voicename }

    static func getDataByLang(_ langid: Int) async -> [MVoice] {
        // SQL: SELECT * FROM vvoices WHERE langid=?
        let url = "\(CommonApi.urlAPI)vvoices?filter=langid,eq,\(langid)&voicetypeid,eq,3"
        return await RestApi.getRecords(MVoices.self, url: url)
    }
}
