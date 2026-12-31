//
//  MLangBlogGroup.swift
//  LollySwiftMac
//
//  Created by 趙偉 on 2023/02/15.
//  Copyright © 2023 趙偉. All rights reserved.
//

import Foundation

@objcMembers
class MLangBlogGroups: HasRecords, @unchecked Sendable {
    typealias RecordType = MLangBlogGroup
    dynamic var records = [MLangBlogGroup]()
}

@objcMembers
class MLangBlogGroup: NSObject, Codable, @unchecked Sendable {
    dynamic var id = 0
    dynamic var langid = 0
    dynamic var groupname = ""
    dynamic var gpid = 0

    enum CodingKeys : String, CodingKey {
        case id
        case langid
        case groupname = "name"
    }

    static func getDataByLang(_ langid: Int) async -> [MLangBlogGroup] {
        // SQL: SELECT * FROM langbloggroups WHERE langid=?
        let url = "\(CommonApi.urlAPI)langbloggroups?filter=langid,eq,\(langid)&order=name"
        return await RestApi.getRecords(MLangBlogGroups.self, url: url)
    }

    static func getDataByLangPost(langid: Int, postid: Int) async -> [MLangBlogGroup] {
        // SQL: SELECT * FROM vlangbloggp WHERE langid=? AND postid=?
        let url = "\(CommonApi.urlAPI)vlangbloggp?filter=langid,eq,\(langid)&filter=postid,eq,\(postid)&order=groupname"
        let gps = await RestApi.getRecords(MLangBlogGPs.self, url: url)
        return gps.map { o in
            MLangBlogGroup().then {
                $0.id = o.groupid
                $0.langid = langid
                $0.groupname = o.groupname
                $0.gpid = o.id
            }
        }
    }

    static func update(item: MLangBlogGroup) async {
        // SQL: UPDATE langbloggroups SET langid=?, name=? WHERE id=?
        let url = "\(CommonApi.urlAPI)langbloggroups/\(item.id)"
        print(await RestApi.update(url: url, body: item.toParameters(isSP: false)))
    }

    static func create(item: MLangBlogGroup) async -> Int {
        // SQL: INSERT INTO langbloggroups (langid, name) VALUES (?,?)
        let url = "\(CommonApi.urlAPI)langbloggroups"
        let id = Int(await RestApi.create(url: url, body: item.toParameters(isSP: false)))!
        print(id)
        return id
    }
}

class MLangBlogGroupEdit {
    let id: String
    @Published var groupname: String

    init(x: MLangBlogGroup) {
        id = "\(x.id)"
        groupname = x.groupname
    }

    func save(to x: MLangBlogGroup) {
        x.groupname = groupname
    }
}
