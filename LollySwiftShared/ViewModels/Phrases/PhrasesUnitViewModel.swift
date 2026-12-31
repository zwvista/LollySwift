//
//  PhrasesUnitViewModel.swift
//  LollySwiftShared
//
//  Created by 趙偉 on 2016/07/08.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation
import Then

@MainActor
class PhrasesUnitViewModel: PhrasesBaseViewModel {
    let inTextbook: Bool
    @Published var arrPhrasesAll = [MUnitPhrase]()
    @Published var arrPhrases = [MUnitPhrase]()
    var hasFilter: Bool { !(textFilter.isEmpty && textbookFilter == 0) }

    init(inTextbook: Bool) {
        self.inTextbook = inTextbook
        super.init()

        $arrPhrasesAll.didSet.combineLatest($indexTextbookFilter.didSet, $textFilter.didSet, $scopeFilter.didSet).sink { [unowned self] _ in
            arrPhrases = arrPhrasesAll
            if !textFilter.isEmpty {
                arrPhrases = arrPhrases.filter { (scopeFilter == "Phrase" ? $0.phrase : $0.translation).lowercased().contains(textFilter.lowercased()) }
            }
            if textbookFilter != 0 {
                arrPhrases = arrPhrases.filter { $0.textbookid == textbookFilter }
            }
        } ~ subscriptions
    }

    func reload() async {
        arrPhrasesAll = inTextbook ? await MUnitPhrase.getDataByTextbook(vmSettings.selectedTextbook, unitPartFrom: vmSettings.usunitpartfrom, unitPartTo: vmSettings.usunitpartto) : await MUnitPhrase.getDataByLang(vmSettings.selectedTextbook.langid, arrTextbooks: vmSettings.arrTextbooks)
    }

    static func update(_ id: Int, seqnum: Int) async {
        await MUnitPhrase.update(id, seqnum: seqnum)
    }

    func update(item: MUnitPhrase) async {
        await MUnitPhrase.update(item: item)
        if let o = await MUnitPhrase.getDataById(item.id, arrTextbooks: vmSettings.arrTextbooks) {
            copyProperties(from: o, to: item)
        }
    }

    func create(item: MUnitPhrase) async {
        let id = await MUnitPhrase.create(item: item)
        if let o = await MUnitPhrase.getDataById(id, arrTextbooks: vmSettings.arrTextbooks) {
            arrPhrasesAll.append(o)
            copyProperties(from: o, to: item)
        }
    }

    static func delete(item: MUnitPhrase) async {
        await MUnitPhrase.delete(item: item)
    }

    func reindex(complete: @escaping (Int) -> Void) async {
        for i in 1...arrPhrasesAll.count {
            let item = arrPhrasesAll[i - 1]
            guard item.seqnum != i else {continue}
            item.seqnum = i
            await PhrasesUnitViewModel.update(item.id, seqnum: item.seqnum)
            complete(i - 1)
        }
    }

    func newUnitPhrase() -> MUnitPhrase {
        MUnitPhrase().then {
            $0.langid = vmSettings.selectedLang.id
            $0.textbookid = vmSettings.ustextbook
            let maxElem = arrPhrasesAll.max{ ($0.unit, $0.part, $0.seqnum) < ($1.unit, $1.part, $1.seqnum) }
            $0.unit = maxElem?.unit ?? vmSettings.usunitto
            $0.part = maxElem?.part ?? vmSettings.uspartto
            $0.seqnum = (maxElem?.seqnum ?? 0) + 1
            $0.textbook = vmSettings.selectedTextbook
        }
    }

    func generateBlogContent() -> String {
        arrPhrasesAll.map { $0.unit }.unique.count > 1 ? "Error: Multiple Units" :
        Array(Dictionary(grouping: arrPhrasesAll) {
            $0.part
        }.values).sorted {
            $0[0].part < $1[0].part
        }.map { arr in
            let s = arr.map { "* \($0.phrase)：\($0.translation)：\n"}.joined(separator: "")
            return "\(arr[0].partstr)\n\(s)"
        }.joined(separator: "")
    }
}
