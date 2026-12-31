//
//  MUserSetting.swift
//  LollySwiftiOS
//
//  Created by 趙偉 on 2016/08/18.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation
import RxSwift
import Alamofire

@objcMembers
class MUserSetting: NSObject, Codable {
    dynamic var id = 0
    dynamic var userid = ""
    dynamic var kind = 0
    dynamic var entityid = 0
    dynamic var value1: String?
    dynamic var value2: String?
    dynamic var value3: String?
    dynamic var value4: String?

    static func getData() -> Single<[MUserSetting]> {
        // SQL: SELECT * FROM usersettings WHERE userid=?
        let url = "\(CommonApi.urlAPI)usersettings?filter=userid,eq,\(globalUser.userid)"
        return RestApi.getRecords(url: url)
    }

    static func update(_ id: Int, body: Parameters) -> Single<()> {
        let url = "\(CommonApi.urlAPI)usersettings/\(id)"
        // SQL: UPDATE usersettings SET value1=? WHERE id=?
        // SQL: UPDATE usersettings SET value2=? WHERE id=?
        // SQL: UPDATE usersettings SET value3=? WHERE id=?
        // SQL: UPDATE usersettings SET value4=? WHERE id=?
        return RestApi.update(url: url, body: body).map { print($0) }
    }

    static func update(info: MUserSettingInfo, intValue: Int) -> Single<()> {
        let body = ["value\(info.valueid)": intValue]
        return update(info.usersettingid, body: body)
    }

    static func update(info: MUserSettingInfo, stringValue: String) -> Single<()> {
        let body = ["value\(info.valueid)": stringValue]
        return update(info.usersettingid, body: body)
    }
}

struct MUserSettingInfo {
    var usersettingid = 0
    var valueid = 0
}
