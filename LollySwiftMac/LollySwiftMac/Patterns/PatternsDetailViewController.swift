//
//  PatternsDetailViewController.swift
//  LollySwiftMac
//
//  Created by 趙偉 on 2020/01/01.
//  Copyright © 2020 趙偉. All rights reserved.
//

import Cocoa
import RxSwift
import RxBinding

@objcMembers
class PatternsDetailViewController: NSViewController {

    @IBOutlet weak var tfID: NSTextField!
    @IBOutlet weak var tfPattern: NSTextField!
    @IBOutlet weak var tfTags: NSTextField!
    @IBOutlet weak var tfTitle: NSTextField!
    @IBOutlet weak var tfURL: NSTextField!

    var complete: (() -> Void)?
    var item: MPattern!

    override func viewDidLoad() {
        super.viewDidLoad()
        tfID.integerValue = item.id
        tfPattern.stringValue = item.pattern
        tfTags.stringValue = item.tags
        tfTitle.stringValue = item.title
        tfURL.stringValue = item.url
    }

    override func viewDidAppear() {
        super.viewDidAppear()
        view.window?.title = item.pattern
    }

    deinit {
        print("DEBUG: \(className) deinit")
    }

}
