//
//  WordsLangViewModel.swift
//  LollySwiftiOS
//
//  Created by 趙偉 on 2016/06/28.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation
import Then

@MainActor
class WordsLangViewModel: WordsBaseViewModel {
    @Published var arrWordsAll = [MLangWord]()
    @Published var arrWords = [MLangWord]()
    var hasFilter: Bool { !textFilter.isEmpty }

    override init() {
        super.init()

        $arrWordsAll.didSet.combineLatest($textFilter.didSet, $scopeFilter.didSet).sink { [unowned self] _ in
            arrWords = arrWordsAll
            if !textFilter.isEmpty {
                arrWords = arrWords.filter { (scopeFilter == "Word" ? $0.word : $0.note).lowercased().contains(textFilter.lowercased()) }
            }
        } ~ subscriptions
    }

    func reload() async {
        arrWordsAll = await MLangWord.getDataByLang(vmSettings.selectedTextbook.langid)
    }

    static func update(item: MLangWord) async {
        await MLangWord.update(item: item)
    }

    static func create(item: MLangWord) async {
        item.id = await MLangWord.create(item: item)
    }

    static func delete(item: MLangWord) async {
        await MLangWord.delete(item: item)
    }

    func newLangWord() -> MLangWord {
        MLangWord().then {
            $0.langid = vmSettings.selectedLang.id
        }
    }

    func getNote(index: Int) async {
        let item = arrWordsAll[index]
        let note = await vmSettings.getNote(word: item.word)
        item.note = note
        await MLangWord.update(item.id, note: note)
    }

    func clearNote(index: Int) async {
        let item = arrWordsAll[index]
        item.note = SettingsViewModel.zeroNote
        await WordsUnitViewModel.update(item.id, note: item.note)
    }

    func getWords(phraseid: Int) async {
        arrWordsAll = await MWordPhrase.getWordsByPhraseId(phraseid)
    }
}
