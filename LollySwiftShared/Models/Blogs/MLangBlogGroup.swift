//
//  MLangBlogGroup.swift
//  LollySwiftMac
//
//  Created by 趙偉 on 2023/02/15.
//  Copyright © 2023 趙偉. All rights reserved.
//

import Foundation
import RxSwift
import RxRelay

@objcMembers
class MLangBlogGroup: NSObject, Codable {
    dynamic var id = 0
    dynamic var langid = 0
    dynamic var groupname = ""
    dynamic var gpid = 0

    enum CodingKeys : String, CodingKey {
        case id
        case langid
        case groupname = "name"
    }

    static func getDataByLang(_ langid: Int) -> Single<[MLangBlogGroup]> {
        // SQL: SELECT * FROM langbloggroups WHERE langid=?
        let url = "\(CommonApi.urlAPI)langbloggroups?filter=langid,eq,\(langid)&order=name"
        return RestApi.getRecords(url: url)
    }

    static func getDataByLangPost(langid: Int, postid: Int) -> Single<[MLangBlogGroup]> {
        // SQL: SELECT * FROM vlangbloggp WHERE langid=? AND postid=?
        let url = "\(CommonApi.urlAPI)vlangbloggp?filter=langid,eq,\(langid)&filter=postid,eq,\(postid)&order=groupname"
        let gps: Single<[MLangBlogGP]> = RestApi.getRecords(url: url)
        return gps.map { $0.map { o in
            MLangBlogGroup().then {
                $0.id = o.groupid
                $0.langid = langid
                $0.groupname = o.groupname
                $0.gpid = o.id
            }
        }}
    }

    static func update(item: MLangBlogGroup) -> Single<()> {
        // SQL: UPDATE langbloggroups SET langid=?, name=? WHERE id=?
        let url = "\(CommonApi.urlAPI)langbloggroups/\(item.id)"
        return RestApi.update(url: url, body: item.toParameters(isSP: false)).map { print($0) }
    }

    static func create(item: MLangBlogGroup) -> Single<Int> {
        // SQL: INSERT INTO langbloggroups (langid, name) VALUES (?,?)
        let url = "\(CommonApi.urlAPI)langbloggroups"
        return RestApi.create(url: url, body: item.toParameters(isSP: false)).map { Int($0)! }.do(onSuccess: { print($0) })
    }
}

class MLangBlogGroupEdit {
    let id: String
    let groupname: BehaviorRelay<String>

    init(x: MLangBlogGroup) {
        id = "\(x.id)"
        groupname = BehaviorRelay(value: x.groupname)
    }

    func save(to x: MLangBlogGroup) {
        x.groupname = groupname.value
    }
}
