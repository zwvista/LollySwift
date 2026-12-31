//
//  MLangBlogGP.swift
//  LollySwiftMac
//
//  Created by 趙偉 on 2023/02/15.
//  Copyright © 2023 趙偉. All rights reserved.
//

import Foundation

@objcMembers
class MLangBlogGPs: HasRecords, @unchecked Sendable {
    typealias RecordType = MLangBlogGP
    dynamic var records = [MLangBlogGP]()
}

@objcMembers
class MLangBlogGP: NSObject, Codable, @unchecked Sendable {
    dynamic var id = 0
    dynamic var langid = 0
    dynamic var groupid = 0
    dynamic var postid = 0
    dynamic var groupname = ""
    dynamic var title = ""
    dynamic var url = ""

    static func create(item: MLangBlogGP) async -> Int {
        // SQL: INSERT INTO langbloggp (groupid, postid) VALUES (?,?)
        let url = "\(CommonApi.urlAPI)langbloggp"
        let id = Int(await RestApi.create(url: url, body: item.toParameters(isSP: false)))!
        print(id)
        return id
    }

    static func delete(_ id: Int) async {
        // SQL: DELETE langbloggp WHERE id=?
        let url = "\(CommonApi.urlAPI)langbloggp/\(id)"
        print(await RestApi.delete(url: url))
    }
}
