//
//  MOnlineTextbook.swift
//  LollySwiftMac
//
//  Created by 趙偉 on 2020/11/11.
//  Copyright © 2020 趙偉. All rights reserved.
//

import Foundation
import RxSwift
import RxRelay

@objcMembers
class MOnlineTextbook: NSObject, Codable {
    dynamic var id = 0
    dynamic var langid = 0
    dynamic var textbookid = 0
    dynamic var textbookname = ""
    dynamic var unit = 0
    dynamic var title = ""
    dynamic var url = ""

    static func getDataByLang(_ langid: Int) -> Single<[MOnlineTextbook]> {
        // SQL: SELECT * FROM vonlinetextbooks WHERE langid=?
        let url = "\(CommonApi.urlAPI)vonlinetextbooks?filter=langid,eq,\(langid)"
        return RestApi.getRecords(url: url)
    }
}
