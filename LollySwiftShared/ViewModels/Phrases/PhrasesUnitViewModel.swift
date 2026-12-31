//
//  PhrasesUnitViewModel.swift
//  LollySwiftShared
//
//  Created by 趙偉 on 2016/07/08.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation
import RxSwift
import RxRelay
import RxBinding
import Then

class PhrasesUnitViewModel: PhrasesBaseViewModel {
    let inTextbook: Bool
    let arrPhrasesAll_ = BehaviorRelay(value: [MUnitPhrase]())
    var arrPhrasesAll: [MUnitPhrase] { get { arrPhrasesAll_.value } set { arrPhrasesAll_.accept(newValue) } }
    let arrPhrases_ = BehaviorRelay(value: [MUnitPhrase]())
    var arrPhrases: [MUnitPhrase] { get { arrPhrases_.value } set { arrPhrases_.accept(newValue) } }
    var hasFilter: Bool { !(textFilter.isEmpty && textbookFilter == 0) }

    init(inTextbook: Bool) {
        self.inTextbook = inTextbook
        super.init()

        Observable.combineLatest(arrPhrasesAll_, indexTextbookFilter_, textFilter_, scopeFilter_).subscribe { [unowned self] _ in
            arrPhrases = arrPhrasesAll
            if !textFilter.isEmpty {
                arrPhrases = arrPhrases.filter { (scopeFilter == "Phrase" ? $0.phrase : $0.translation).lowercased().contains(textFilter.lowercased()) }
            }
            if textbookFilter != 0 {
                arrPhrases = arrPhrases.filter { $0.textbookid == textbookFilter }
            }
        } ~ rx.disposeBag
    }

    func reload() -> Single<()> {
        (inTextbook ? MUnitPhrase.getDataByTextbook(vmSettings.selectedTextbook, unitPartFrom: vmSettings.usunitpartfrom, unitPartTo: vmSettings.usunitpartto) : MUnitPhrase.getDataByLang(vmSettings.selectedTextbook.langid, arrTextbooks: vmSettings.arrTextbooks))
        .map { [unowned self] in
            arrPhrasesAll = $0
        }
    }

    static func update(_ id: Int, seqnum: Int) -> Single<()> {
        MUnitPhrase.update(id, seqnum: seqnum)
    }

    func update(item: MUnitPhrase) -> Single<()> {
        MUnitPhrase.update(item: item).flatMap { [unowned self] in
            MUnitPhrase.getDataById(item.id, arrTextbooks: vmSettings.arrTextbooks)
        }.map {
            if let o = $0 { copyProperties(from: o, to: item) }
        }
    }

    func create(item: MUnitPhrase) -> Single<()> {
        MUnitPhrase.create(item: item).flatMap { [unowned self] in
            MUnitPhrase.getDataById($0, arrTextbooks: vmSettings.arrTextbooks)
        }.map { [unowned self] in
            if let o = $0 {
                arrPhrasesAll.append(o)
                copyProperties(from: o, to: item)
            }
        }
    }

    static func delete(item: MUnitPhrase) -> Single<()> {
        MUnitPhrase.delete(item: item)
    }

    func reindex(complete: @escaping (Int) -> Void) {
        for i in 1...arrPhrasesAll.count {
            let item = arrPhrasesAll[i - 1]
            guard item.seqnum != i else {continue}
            item.seqnum = i
            PhrasesUnitViewModel.update(item.id, seqnum: item.seqnum).subscribe { _ in
                complete(i - 1)
            } ~ rx.disposeBag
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
