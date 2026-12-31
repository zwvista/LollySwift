//
//  MAutoCorrect.swift
//  LollySwiftMac
//
//  Created by 趙偉 on 2018/10/27.
//  Copyright © 2018 趙偉. All rights reserved.
//

import Foundation
import RxSwift

@objcMembers
class MAutoCorrect: Codable {
    dynamic var id = 0
    dynamic var langid = 0
    dynamic var seqnum = 0
    dynamic var input = ""
    dynamic var extended = ""
    dynamic var basic = ""

    static func getDataByLang(_ langid: Int) -> Single<[MAutoCorrect]> {
        // SQL: SELECT * FROM autocorrect WHERE langid=?
        let url = "\(CommonApi.urlAPI)autocorrect?filter=langid,eq,\(langid)"
        return RestApi.getRecords(url: url)
    }

    static func autoCorrect(text: String, arrAutoCorrect: [MAutoCorrect], colFunc1: (MAutoCorrect) -> String, colFunc2: (MAutoCorrect) -> String) -> String {
        arrAutoCorrect.reduce(text) { (str, row) in
            str.replacingOccurrences(of: colFunc1(row), with: colFunc2(row))
        }
    }
}
