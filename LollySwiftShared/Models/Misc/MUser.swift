//
//  MUser.swift
//  LollySwiftiOS
//
//  Created by 趙偉 on 2021/04/09.
//  Copyright © 2021 趙 偉. All rights reserved.
//

import Foundation
import RxSwift

@objcMembers
class MUser: NSObject, Codable {
    dynamic var id = 0
    dynamic var userid = ""
    dynamic var username = ""
    dynamic var password = ""

    static func getData(username: String, password: String) -> Single<[MUser]> {
        // SQL: SELECT * FROM usersettings WHERE username=? AND password=?
        let url = "\(CommonApi.urlAPI)users?filter=username,eq,\(username)&filter=password,eq,\(password)"
        return RestApi.getRecords(url: url)
    }
}
