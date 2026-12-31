//
//  OnlineTextbooksDetailViewController.swift
//  LollySwiftMac
//
//  Created by 趙偉 on 2020/01/01.
//  Copyright © 2020 趙偉. All rights reserved.
//

import Cocoa
import RxSwift
import RxBinding

@objcMembers
class OnlineTextbooksDetailViewController: NSViewController {

    @IBOutlet weak var tfID: NSTextField!
    @IBOutlet weak var tfOnlineTextbook: NSTextField!
    @IBOutlet weak var tfUnit: NSTextField!
    @IBOutlet weak var tfTitle: NSTextField!
    @IBOutlet weak var tfURL: NSTextField!

    var complete: (() -> Void)?
    var item: MOnlineTextbook!

    override func viewDidLoad() {
        super.viewDidLoad()
        tfID.integerValue = item.id
        tfOnlineTextbook.stringValue = item.textbookname
        tfUnit.integerValue = item.unit
        tfTitle.stringValue = item.title
        tfURL.stringValue = item.url
    }

    override func viewDidAppear() {
        super.viewDidAppear()
        view.window?.title = item.title
    }

    deinit {
        print("DEBUG: \(className) deinit")
    }

}
