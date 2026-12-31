//
//  WordsUnitViewModel.swift
//  LollySwiftiOS
//
//  Created by 趙偉 on 2016/06/28.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation
import Then

@MainActor
class WordsUnitViewModel: WordsBaseViewModel {
    let inTextbook: Bool
    @Published var arrWordsAll = [MUnitWord]()
    @Published var arrWords = [MUnitWord]()
    var hasFilter: Bool { !(textFilter.isEmpty && textbookFilter == 0) }

    init(inTextbook: Bool) {
        self.inTextbook = inTextbook
        super.init()

        $arrWordsAll.didSet.combineLatest($indexTextbookFilter.didSet, $textFilter.didSet, $scopeFilter.didSet).sink { [unowned self] _ in
            arrWords = arrWordsAll
            if !textFilter.isEmpty {
                arrWords = arrWords.filter { (scopeFilter == "Word" ? $0.word : $0.note).lowercased().contains(textFilter.lowercased()) }
            }
            if textbookFilter != 0 {
                arrWords = arrWords.filter { $0.textbookid == textbookFilter }
            }
        } ~ subscriptions
    }

    func reload() async {
        arrWordsAll = inTextbook ? await MUnitWord.getDataByTextbook(vmSettings.selectedTextbook, unitPartFrom: vmSettings.usunitpartfrom, unitPartTo: vmSettings.usunitpartto) : await MUnitWord.getDataByLang(vmSettings.selectedTextbook.langid, arrTextbooks: vmSettings.arrTextbooks)
    }

    static func update(_ id: Int, seqnum: Int) async {
        await MUnitWord.update(id, seqnum: seqnum)
    }

    static func update(_ wordid: Int, note: String) async {
        await MLangWord.update(wordid, note: note)
    }

    func update(item: MUnitWord) async {
        let result = await MUnitWord.update(item: item)
        if let o = await MUnitWord.getDataById(item.id, arrTextbooks: vmSettings.arrTextbooks) {
            let b = result == "2" || result == "4"
            copyProperties(from: o, to: item)
            if b || item.note.isEmpty {
                await getNote(item: item)
            }
        }
    }

    func create(item: MUnitWord) async {
        let id = await MUnitWord.create(item: item)
        if let o = await MUnitWord.getDataById(id, arrTextbooks: vmSettings.arrTextbooks) {
            arrWordsAll.append(o)
            copyProperties(from: o, to: item)
            if item.note.isEmpty {
                await getNote(item: item)
            }
        }
    }

    static func delete(item: MUnitWord) async {
        await MUnitWord.delete(item: item)
    }

    func reindex(complete: @escaping (Int) -> Void) async {
        for i in 1...arrWordsAll.count {
            let item = arrWordsAll[i - 1]
            guard item.seqnum != i else {continue}
            item.seqnum = i
            await WordsUnitViewModel.update(item.id, seqnum: item.seqnum)
            complete(i - 1)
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

    func getNote(index: Int) async {
        let item = arrWordsAll[index]
        await getNote(item: item)
    }

    func getNote(item: MUnitWord) async {
        let note = await vmSettings.getNote(word: item.word)
        item.note = note
        await WordsUnitViewModel.update(item.wordid, note: note)
    }

    func getNotes(ifEmpty: Bool, oneComplete: @escaping (Int) -> Void, allComplete: @escaping () -> Void) async {
        await vmSettings.getNotes(wordCount: arrWordsAll.count, isNoteEmpty: { [unowned self] in
            !ifEmpty || (arrWordsAll[$0].note).isEmpty
        }, getOne: { [unowned self] i in
            await getNote(index: i)
            oneComplete(i)
        }, allComplete: allComplete)
    }

    func clearNote(index: Int) async {
        let item = arrWordsAll[index]
        await clearNote(item: item)
    }

    func clearNote(item: MUnitWord) async {
        item.note = SettingsViewModel.zeroNote
        await WordsUnitViewModel.update(item.wordid, note: item.note)
    }

    func clearNotes(ifEmpty: Bool, oneComplete: @escaping (Int) -> Void) async {
        await vmSettings.clearNotes(wordCount: arrWordsAll.count, isNoteEmpty: { [unowned self] in
            !ifEmpty || arrWordsAll[$0].note.isEmpty
        }, getOne: { [unowned self] i in
            await clearNote(index: i)
            oneComplete(i)
        })
    }
}
