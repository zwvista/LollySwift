//
//  MUSMapping.swift
//  LollySwiftMac
//
//  Created by 趙偉 on 2019/06/26.
//  Copyright © 2019 趙偉. All rights reserved.
//

import Foundation

@objcMembers
class MUSMappings: HasRecords, @unchecked Sendable {
    typealias RecordType = MUSMapping
    dynamic var records = [MUSMapping]()
}

class MUSMapping: NSObject, Codable, @unchecked Sendable {
    dynamic var id = 0
    dynamic var name = ""
    dynamic var kind = 0
    dynamic var entityid = 0
    dynamic var valueid = 0
    dynamic var level = 0

    static let name_uslang = "uslang"
    static let name_usrowsperpageoptions = "usrowsperpageoptions"
    static let name_usrowsperpage = "usrowsperpage"
    static let name_uslevelcolors = "uslevelcolors"
    static let name_usscaninterval = "usscaninterval"
    static let name_usreviewinterval = "usreviewinterval"

    static let name_ustextbook = "ustextbook"
    static let name_usdictreference = "usdictreference"
    static let name_usdictnote = "usdictnote"
    static let name_usdictsreference = "usdictsreference"
    static let name_usdicttranslation = "usdicttranslation"
    static let name_usmacvoice = "usmacvoice"
    static let name_usiosvoice = "usiosvoice"
    static let name_usandroidvoice = "usandroidvoice"
    static let name_uswebvoice = "uswebvoice"
    static let name_uswindowsvoice = "uswindowsvoice"

    static let name_usunitfrom = "usunitfrom"
    static let name_uspartfrom = "uspartfrom"
    static let name_usunitto = "usunitto"
    static let name_uspartto = "uspartto"

    static func getData() async -> [MUSMapping] {
        // SQL: SELECT * FROM usmappings
        let url = "\(CommonApi.urlAPI)usmappings"
        return await RestApi.getRecords(MUSMappings.self, url: url)
    }
}
