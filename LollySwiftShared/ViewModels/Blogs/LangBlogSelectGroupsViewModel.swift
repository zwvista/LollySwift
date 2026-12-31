//
//  LangBlogSelectGroupsViewModel.swift
//  LollySwiftMac
//
//  Created by 趙偉 on 2023/02/19.
//  Copyright © 2023 趙偉. All rights reserved.
//

import Foundation
import RxSwift
import RxRelay
import RxBinding

class LangBlogSelectGroupsViewModel: NSObject {
    var itemPost: MLangBlogPost
    var groupsAvailable = [MLangBlogGroup]()
    var groupsSelected = [MLangBlogGroup]()
    var groupsSelectedOriginal = [MLangBlogGroup]()

    init(item: MLangBlogPost, complete: @escaping () -> Void) {
        self.itemPost = item
        super.init()
        Single.zip(MLangBlogGroup.getDataByLangPost(langid: item.langid, postid: item.id),
                   MLangBlogGroup.getDataByLang(item.langid)).subscribe { [unowned self] result in
            groupsSelected = result.0
            groupsAvailable = result.1.filter { o in
                groupsSelected.allSatisfy { $0.id != o.id }
            }
            complete()
        } ~ rx.disposeBag
    }

    func updateGroups() {
        groupsAvailable.sort { $0.groupname < $1.groupname }
        groupsSelected.sort { $0.groupname < $1.groupname }
    }
    func addGroups(arr: [MLangBlogGroup]) {
        groupsAvailable.removeAll { o in arr.contains(o) }
        groupsSelected.append(contentsOf: arr)
        updateGroups()
    }
    func removeGroups(arr: [MLangBlogGroup]) {
        groupsAvailable.append(contentsOf: arr)
        groupsSelected.removeAll { o in arr.contains(o) }
        updateGroups()
    }
    func removeAllGroups() {
        groupsAvailable.append(contentsOf: groupsSelected)
        groupsSelected.removeAll()
        updateGroups()
    }
    func onOK() -> Single<()> {
        let groupsRemove = groupsSelectedOriginal.filter { o in
            groupsSelected.allSatisfy { $0.id != o.id }
        }
        let groupsAdd = groupsSelected.filter { o in
            groupsSelectedOriginal.allSatisfy { $0.id != o.id }
        }
        var o2 = Single.just(())
        for o in groupsRemove {
            o2 = o2.flatMap { MLangBlogGP.delete(o.gpid) }
        }
        for o in groupsAdd {
            let item = MLangBlogGP().then {
                $0.groupid = o.id
                $0.postid = itemPost.id
            }
            o2 = o2.flatMap { MLangBlogGP.create(item: item).map {_ in } }
        }
        return o2
    }
}
