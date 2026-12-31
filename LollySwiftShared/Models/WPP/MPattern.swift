//
//  MPattern.swift
//  LollySwiftShared
//
//  Created by 趙偉 on 2016/07/07.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation
import RxSwift
import RxRelay

@objcMembers
class MPattern: NSObject, Codable {
    dynamic var id = 0
    dynamic var langid = 0
    dynamic var pattern = ""
    dynamic var tags = ""
    dynamic var title = ""
    dynamic var url = ""

    static func getDataByLang(_ langid: Int) -> Single<[MPattern]> {
        // SQL: SELECT * FROM patterns WHERE langid=?
        let url = "\(CommonApi.urlAPI)patterns?filter=langid,eq,\(langid)&order=pattern"
        return RestApi.getRecords(url: url)
    }
}
