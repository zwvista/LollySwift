//
//  MUserSetting.swift
//  LollySwiftiOS
//
//  Created by 趙偉 on 2016/08/18.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation
import Alamofire

@objcMembers
class MUserSettings: HasRecords, @unchecked Sendable {
    typealias RecordType = MUserSetting
    dynamic var records = [MUserSetting]()
}

@objcMembers
class MUserSetting: NSObject, Codable, @unchecked Sendable {
    dynamic var id = 0
    dynamic var userid = ""
    dynamic var kind = 0
    dynamic var entityid = 0
    dynamic var value1: String?
    dynamic var value2: String?
    dynamic var value3: String?
    dynamic var value4: String?

    static func getData() async -> [MUserSetting] {
        // SQL: SELECT * FROM usersettings WHERE userid=?
        let url = "\(CommonApi.urlAPI)usersettings?filter=userid,eq,\(globalUser.userid)"
        return await RestApi.getRecords(MUserSettings.self, url: url)
    }

    static func update(_ id: Int, body: Parameters) async {
        let url = "\(CommonApi.urlAPI)usersettings/\(id)"
        // SQL: UPDATE usersettings SET value1=? WHERE id=?
        // SQL: UPDATE usersettings SET value2=? WHERE id=?
        // SQL: UPDATE usersettings SET value3=? WHERE id=?
        // SQL: UPDATE usersettings SET value4=? WHERE id=?
        print(await RestApi.update(url: url, body: body))
    }

    static func update(info: MUserSettingInfo, intValue: Int) async {
        let body = ["value\(info.valueid)": intValue]
        await update(info.usersettingid, body: body)
    }

    static func update(info: MUserSettingInfo, stringValue: String) async {
        let body = ["value\(info.valueid)": stringValue]
        await update(info.usersettingid, body: body)
    }
}

struct MUserSettingInfo {
    var usersettingid = 0
    var valueid = 0
}
