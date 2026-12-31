//
//  MLangBlogPost.swift
//  LollySwiftMac
//
//  Created by 趙偉 on 2023/02/15.
//  Copyright © 2023 趙偉. All rights reserved.
//

import Foundation

@objcMembers
class MLangBlogPostContents: HasRecords, @unchecked Sendable {
    typealias RecordType = MLangBlogPostContent
    dynamic var records = [MLangBlogPostContent]()
}

@objcMembers
class MLangBlogPostContent: NSObject, Codable, @unchecked Sendable {
    dynamic var id = 0
    dynamic var title = ""
    dynamic var content: String? = ""

    static func getDataById(_ id: Int) async -> MLangBlogPostContent? {
        // SQL: SELECT * FROM langblogposts WHERE id=?
        let url = "\(CommonApi.urlAPI)langblogposts?filter=id,eq,\(id)"
        let arr = await RestApi.getRecords(MLangBlogPostContents.self, url: url)
        return arr.isEmpty ? nil : arr[0]
    }

    static func update(item: MLangBlogPostContent) async {
        // SQL: UPDATE langblogposts SET content=? WHERE id=?
        let url = "\(CommonApi.urlAPI)langblogposts/\(item.id)"
        print(await RestApi.update(url: url, body: item.toParameters(isSP: false)))
    }
}
