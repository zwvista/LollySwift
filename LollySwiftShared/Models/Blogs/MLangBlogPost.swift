//
//  MLangBlogPost.swift
//  LollySwiftMac
//
//  Created by 趙偉 on 2023/02/15.
//  Copyright © 2023 趙偉. All rights reserved.
//

import Foundation
import RxSwift
import RxRelay

@objcMembers
class MLangBlogPost: NSObject, Codable {
    dynamic var id = 0
    dynamic var langid = 0
    dynamic var title = ""
    dynamic var url = ""
    dynamic var gpid = 0

    enum CodingKeys : String, CodingKey {
        case id
        case langid
        case title
        case url
    }

    static func getDataByLang(_ langid: Int) -> Single<[MLangBlogPost]> {
        // SQL: SELECT * FROM langblogposts WHERE langid=?
        let url = "\(CommonApi.urlAPI)langblogposts?filter=langid,eq,\(langid)&order=title"
        return RestApi.getRecords(url: url)
    }

    static func getDataByLangGroup(langid: Int, groupid: Int) -> Single<[MLangBlogPost]> {
        // SQL: SELECT * FROM vlangbloggp WHERE langid=? AND groupid=?
        let url = "\(CommonApi.urlAPI)vlangbloggp?filter=langid,eq,\(langid)&filter=groupid,eq,\(groupid)&order=title"
        let gps: Single<[MLangBlogGP]> = RestApi.getRecords(url: url)
        return gps.map { $0.map { o in
            MLangBlogPost().then {
                $0.id = o.postid
                $0.langid = langid
                $0.title = o.title
                $0.url = o.url
                $0.gpid = o.id
            }
        }}
    }

    static func update(item: MLangBlogPost) -> Single<()> {
        // SQL: UPDATE langblogposts SET langid=?, title=?, url=? WHERE id=?
        let url = "\(CommonApi.urlAPI)langblogposts/\(item.id)"
        return RestApi.update(url: url, body: item.toParameters(isSP: false)).map { print($0) }
    }

    static func create(item: MLangBlogPost) -> Single<Int> {
        // SQL: INSERT INTO langblogposts (langid, title, url) VALUES (?,?,?)
        let url = "\(CommonApi.urlAPI)langblogposts"
        return RestApi.create(url: url, body: item.toParameters(isSP: false)).map { Int($0)! }.do(onSuccess: { print($0) })
    }
}

class MLangBlogPostEdit {
    let id: String
    let title: BehaviorRelay<String>
    let url: BehaviorRelay<String>

    init(x: MLangBlogPost) {
        id = "\(x.id)"
        title = BehaviorRelay(value: x.title)
        url = BehaviorRelay(value: x.url)
    }

    func save(to x: MLangBlogPost) {
        x.title = title.value
        x.url = url.value
    }
}
