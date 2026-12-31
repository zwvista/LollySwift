//
//  WordsLangViewModel.swift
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

class WordsLangViewModel: WordsBaseViewModel {
    var arrWordsAll_ = BehaviorRelay(value: [MLangWord]())
    var arrWordsAll: [MLangWord] { get { arrWordsAll_.value } set { arrWordsAll_.accept(newValue) } }
    var arrWords_ = BehaviorRelay(value: [MLangWord]())
    var arrWords: [MLangWord] { get { arrWords_.value } set { arrWords_.accept(newValue) } }
    var hasFilter: Bool { !textFilter.isEmpty }

    override init() {
        super.init()

        Observable.combineLatest(arrWordsAll_, textFilter_, scopeFilter_).subscribe { [unowned self] _ in
            arrWords = arrWordsAll
            if !textFilter.isEmpty {
                arrWords = arrWords.filter { (scopeFilter == "Word" ? $0.word : $0.note).lowercased().contains(textFilter.lowercased()) }
            }
        } ~ rx.disposeBag
    }

    func reload() -> Single<()> {
        MLangWord.getDataByLang(vmSettings.selectedTextbook.langid).map { [unowned self] in
            arrWordsAll = $0
        }
    }

    static func update(item: MLangWord) -> Single<()> {
        MLangWord.update(item: item)
    }

    static func create(item: MLangWord) -> Single<()> {
        MLangWord.create(item: item).map {
            item.id = $0
        }
    }

    static func delete(item: MLangWord) -> Single<()> {
        MLangWord.delete(item: item)
    }

    func newLangWord() -> MLangWord {
        MLangWord().then {
            $0.langid = vmSettings.selectedLang.id
        }
    }

    func getNote(index: Int) -> Single<()> {
        let item = arrWordsAll[index]
        return vmSettings.getNote(word: item.word).flatMap { note in
            item.note = note
            return MLangWord.update(item.id, note: note)
        }
    }

    func clearNote(index: Int) -> Single<()> {
        let item = arrWordsAll[index]
        item.note = SettingsViewModel.zeroNote
        return WordsUnitViewModel.update(item.id, note: item.note)
    }

    func getWords(phraseid: Int) -> Single<()> {
        MWordPhrase.getWordsByPhraseId(phraseid).map { [unowned self] in
            arrWordsAll = $0
        }
    }
}
