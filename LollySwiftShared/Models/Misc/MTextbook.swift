//
//  MTextbook.swift
//  LollySwiftShared
//
//  Created by 趙偉 on 2016/06/09.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation

@objcMembers
class MTextbooks: HasRecords, @unchecked Sendable {
    typealias RecordType = MTextbook
    dynamic var records = [MTextbook]()
}

@objcMembers
class MTextbook: NSObject, Codable, @unchecked Sendable {
    dynamic var id = 0
    dynamic var langid = 0
    dynamic var textbookname = ""
    dynamic var units = ""
    dynamic var parts = ""
    dynamic var isonline = false

    enum CodingKeys : String, CodingKey {
        case id
        case langid
        case textbookname = "name"
        case units
        case parts
        case isonline
    }

    var arrUnits = [MSelectItem]()
    var arrParts = [MSelectItem]()
    func unitstr(_ unit: Int) -> String {
        arrUnits.first { $0.value == unit }!.label
    }
    func partstr(_ part: Int) -> String {
        arrParts.first { $0.value == part }!.label
    }

    override var description: String { textbookname }

    static func getDataByLang(_ langid: Int, arrUserSettings: [MUserSetting]) async -> [MTextbook] {
        // SQL: SELECT * FROM textbooks WHERE langid=?
        let url = "\(CommonApi.urlAPI)textbooks?filter=langid,eq,\(langid)"
        var o = await RestApi.getRecords(MTextbooks.self, url: url)
        o = o.filter { row in arrUserSettings.contains { $0.kind == 11 && $0.entityid == row.id } }
        func f(units: String) -> [String] {
            if let m = units.firstMatch(of: /units,(\d+)/) {
                let n = Int(m.1)!
                return (1...n).map{ String($0) }
            } else if let m = units.firstMatch(of: /pages,(\d+),(\d+)/) {
                let (n1, n2) = (Int(m.1)!, Int(m.2)!)
                let n = (n1 + n2 - 1) / n2
                return (1...n).map { "\($0 * n2 - n2 + 1)~\($0 * n2)" }
            } else if let m = units.firstMatch(of: /custom,(.+)/) {
                return m.1.split(separator: ",").map { String($0) }
            } else {
                return []
            }
        }
        o.forEach { row in
            row.arrUnits = f(units: row.units).enumerated().map { MSelectItem(value: $0.0 + 1, label: $0.1) }
            row.arrParts = row.parts.split(separator: ",").enumerated().map { MSelectItem(value: $0.0 + 1, label: String($0.1)) }
        }
        return o
    }

    static func update(item: MTextbook) async {
        // SQL: UPDATE textbooks SET name=?, units=?, parts=? WHERE id=?
        let url = "\(CommonApi.urlAPI)textbooks/\(item.id)"
        print(await RestApi.update(url: url, body: item.toParameters(isSP: false)))
    }

    static func create(item: MTextbook) async -> Int {
        // SQL: INSERT INTO textbooks (id, langid, name, units, parts) VALUES (?,?,?,?,?)
        let url = "\(CommonApi.urlAPI)textbooks"
        let id = Int(await RestApi.create(url: url, body: item.toParameters(isSP: false)))!
        print(id)
        return id
    }
}

class MTextbookEdit {
    let id: String
    @Published var textbookname: String
    @Published var units: String
    @Published var parts: String

    init(x: MTextbook) {
        id = "\(x.id)"
        textbookname = x.textbookname
        units = x.units
        parts = x.parts
    }

    func save(to x: MTextbook) {
        x.textbookname = textbookname
        x.units = units
        x.parts = parts
    }
}
