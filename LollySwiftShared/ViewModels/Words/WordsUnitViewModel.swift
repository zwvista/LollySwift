//
//  WordsUnitViewModel.swift
//  LollySwiftiOS
//
//  Created by 趙偉 on 2016/06/28.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation
import RxSwift
import RxRelay
import RxBinding
import Then

class WordsUnitViewModel: WordsBaseViewModel {
    let inTextbook: Bool
    let arrWordsAll_ = BehaviorRelay(value: [MUnitWord]())
    var arrWordsAll: [MUnitWord] { get { arrWordsAll_.value } set { arrWordsAll_.accept(newValue) } }
    let arrWords_ = BehaviorRelay(value: [MUnitWord]())
    var arrWords: [MUnitWord] { get { arrWords_.value } set { arrWords_.accept(newValue) } }
    var hasFilter: Bool { !(textFilter.isEmpty && textbookFilter == 0) }

    init(inTextbook: Bool) {
        self.inTextbook = inTextbook
        super.init()

        Observable.combineLatest(arrWordsAll_, indexTextbookFilter_, textFilter_, scopeFilter_).subscribe { [unowned self] _ in
            arrWords = arrWordsAll
            if !textFilter.isEmpty {
                arrWords = arrWords.filter { (scopeFilter == "Word" ? $0.word : $0.note).lowercased().contains(textFilter.lowercased()) }
            }
            if textbookFilter != 0 {
                arrWords = arrWords.filter { $0.textbookid == textbookFilter }
            }
        } ~ rx.disposeBag
    }

    func reload() -> Single<()> {
        (inTextbook ? MUnitWord.getDataByTextbook(vmSettings.selectedTextbook, unitPartFrom: vmSettings.usunitpartfrom, unitPartTo: vmSettings.usunitpartto) : MUnitWord.getDataByLang(vmSettings.selectedTextbook.langid, arrTextbooks: vmSettings.arrTextbooks))
        .map { [unowned self] in
            arrWordsAll = $0
        }
    }

    static func update(_ id: Int, seqnum: Int) -> Single<()> {
        MUnitWord.update(id, seqnum: seqnum)
    }

    static func update(_ wordid: Int, note: String) -> Single<()> {
        MLangWord.update(wordid, note: note)
    }

    func update(item: MUnitWord) -> Single<()> {
        MUnitWord.update(item: item).flatMap { [unowned self] result in
            MUnitWord.getDataById(item.id, arrTextbooks: vmSettings.arrTextbooks).map { ($0, result) }
        }.flatMap { [unowned self] (o, result) in
            if let o = o {
                let b = result == "2" || result == "4"
                copyProperties(from: o, to: item)
                return b || item.note.isEmpty ? getNote(item: item) : Single.just(())
            } else {
                return Single.just(())
            }
        }
    }

    func create(item: MUnitWord) -> Single<()> {
        MUnitWord.create(item: item).flatMap { [unowned self] in
            MUnitWord.getDataById($0, arrTextbooks: vmSettings.arrTextbooks)
        }.flatMap { [unowned self] o in
            if let o = o {
                var arr = arrWordsAll
                arr.append(o)
                arrWordsAll = arr
                copyProperties(from: o, to: item)
                return item.note.isEmpty ? getNote(item: item) : Single.just(())
            } else {
                return Single.just(())
            }
        }
    }

    static func delete(item: MUnitWord) -> Single<()> {
        MUnitWord.delete(item: item)
    }

    func reindex(complete: @escaping (Int) -> Void) {
        for i in 1...arrWordsAll.count {
            let item = arrWordsAll[i - 1]
            guard item.seqnum != i else {continue}
            item.seqnum = i
            WordsUnitViewModel.update(item.id, seqnum: item.seqnum).subscribe { _ in
                complete(i - 1)
            } ~ rx.disposeBag
        }
    }

    func newUnitWord() -> MUnitWord {
        MUnitWord().then {
            $0.langid = vmSettings.selectedLang.id
            $0.textbookid = vmSettings.ustextbook
            let maxElem = arrWordsAll.max { ($0.unit, $0.part, $0.seqnum) < ($1.unit, $1.part, $1.seqnum) }
            $0.unit = maxElem?.unit ?? vmSettings.usunitto
            $0.part = maxElem?.part ?? vmSettings.uspartto
            $0.seqnum = (maxElem?.seqnum ?? 0) + 1
            $0.textbook = vmSettings.selectedTextbook
        }
    }

    func getNote(index: Int) -> Single<()> {
        getNote(item: arrWordsAll[index])
    }

    func getNote(item: MUnitWord) -> Single<()> {
        vmSettings.getNote(word: item.word).flatMap { note in
            item.note = note
            return WordsUnitViewModel.update(item.wordid, note: note)
        }
    }

    func getNotes(ifEmpty: Bool, oneComplete: @escaping (Int) -> Void, allComplete: @escaping () -> Void) {
        vmSettings.getNotes(wordCount: arrWordsAll.count, isNoteEmpty: { [unowned self] in
            !ifEmpty || (arrWordsAll[$0].note).isEmpty
        }, getOne: { [unowned self] i in
            getNote(index: i).subscribe { _ in
                oneComplete(i)
            } ~ rx.disposeBag
        }, allComplete: allComplete) ~ rx.disposeBag
    }

    func clearNote(index: Int) -> Single<()> {
        let item = arrWordsAll[index]
        item.note = SettingsViewModel.zeroNote
        return WordsUnitViewModel.update(item.wordid, note: item.note)
    }

    func clearNotes(ifEmpty: Bool, oneComplete: @escaping (Int) -> Void) -> Single<()> {
        vmSettings.clearNotes(wordCount: arrWordsAll.count, isNoteEmpty: { [unowned self] in
            !ifEmpty || arrWordsAll[$0].note.isEmpty
        }, getOne: { [unowned self] i in
            clearNote(index: i).do(onSuccess: { oneComplete(i) })
        })
    }
}
