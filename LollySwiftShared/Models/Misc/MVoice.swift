//
//  MVoice.swift
//  LollySwiftShared
//
//  Created by zhaowei on 2019/03/09.
//  Copyright (c) 2019年 趙 偉. All rights reserved.
//

import Foundation
import RxSwift

@objcMembers
class MVoice: NSObject, Codable {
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

    static func getDataByLang(_ langid: Int) -> Single<[MVoice]> {
        // SQL: SELECT * FROM vvoices WHERE langid=?
        let url = "\(CommonApi.urlAPI)vvoices?filter=langid,eq,\(langid)&voicetypeid,eq,3"
        return RestApi.getRecords(url: url)
    }
}
