//
//  MLanguage.swift
//  LollySwiftShared
//
//  Created by zhaowei on 2014/11/07.
//  Copyright (c) 2014年 趙 偉. All rights reserved.
//

import Foundation
import RxSwift

@objcMembers
class MLanguage: NSObject, Codable {
    dynamic var id = 0
    dynamic var langname = ""

    override var description: String { langname }

    enum CodingKeys : String, CodingKey {
        case id
        case langname = "name"
    }

    static func getData() -> Single<[MLanguage]> {
        // SQL: SELECT * FROM languages WHERE id<>0
        let url = "\(CommonApi.urlAPI)languages?filter=id,neq,0"
        return RestApi.getRecords(url: url)
    }
}
