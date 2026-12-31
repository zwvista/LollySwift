//
//  MLangBlogPost.swift
//  LollySwiftMac
//
//  Created by 趙偉 on 2023/02/15.
//  Copyright © 2023 趙偉. All rights reserved.
//

import Foundation

@objcMembers
class MLangBlogPosts: HasRecords, @unchecked Sendable {
    typealias RecordType = MLangBlogPost
    dynamic var records = [MLangBlogPost]()
}

@objcMembers
class MLangBlogPost: NSObject, Codable, @unchecked Sendable {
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

    static func getDataByLang(_ langid: Int) async -> [MLangBlogPost] {
        // SQL: SELECT * FROM langblogposts WHERE langid=?
        let url = "\(CommonApi.urlAPI)langblogposts?filter=langid,eq,\(langid)&order=title"
        return await RestApi.getRecords(MLangBlogPosts.self, url: url)
    }

    static func getDataByLangGroup(langid: Int, groupid: Int) async -> [MLangBlogPost] {
        // SQL: SELECT * FROM vlangbloggp WHERE langid=? AND groupid=?
        let url = "\(CommonApi.urlAPI)vlangbloggp?filter=langid,eq,\(langid)&filter=groupid,eq,\(groupid)&order=title"
        let gps = await RestApi.getRecords(MLangBlogGPs.self, url: url)
        return gps.map { o in
            MLangBlogPost().then {
                $0.id = o.postid
                $0.langid = langid
                $0.title = o.title
                $0.url = o.url
                $0.gpid = o.id
            }
        }
    }

    static func update(item: MLangBlogPost) async {
        // SQL: UPDATE langblogposts SET langid=?, title=?, url=? WHERE id=?
        let url = "\(CommonApi.urlAPI)langblogposts/\(item.id)"
        print(await RestApi.update(url: url, body: item.toParameters(isSP: false)))
    }

    static func create(item: MLangBlogPost) async -> Int {
        // SQL: INSERT INTO langblogposts (langid, title, url) VALUES (?,?,?)
        let url = "\(CommonApi.urlAPI)langblogposts"
        let id = Int(await RestApi.create(url: url, body: item.toParameters(isSP: false)))!
        print(id)
        return id
    }
}

class MLangBlogPostEdit {
    let id: String
    @Published var title: String
    @Published var url: String

    init(x: MLangBlogPost) {
        id = "\(x.id)"
        title = x.title
        url = x.url
    }

    func save(to x: MLangBlogPost) {
        x.title = title
        x.url = url
    }
}
