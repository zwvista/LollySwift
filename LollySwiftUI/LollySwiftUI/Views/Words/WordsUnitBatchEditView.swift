//
//  WordsUnitBatchEditView.swift
//  LollySwiftUI
//
//  Created by 趙偉 on 2022/12/29.
//

import SwiftUI

struct WordsUnitBatchEditView: View {
    @StateObject var vm: WordsUnitViewModel
    @Binding var showBatch: Bool
    var body: some View {
        Form {
            HStack {
                Text("unit:")
                Spacer()
//                Picker("", selection: $vmEdit.itemEdit.indexUNIT) {
//                    ForEach(vmSettings.arrUnits.indices, id: \.self) {
//                        Text(vmSettings.arrUnits[$0].label)
//                    }
//                }
            }
            HStack {
                Text("part:")
                Spacer()
//                Picker("", selection: $vmEdit.itemEdit.indexPART) {
//                    ForEach(vmSettings.arrParts.indices, id: \.self) {
//                        Text(vmSettings.arrParts[$0].label)
//                    }
//                }
            }
            HStack {
                Text("seqnum:")
                Spacer()
//                TextField("seqnum", text: $vmEdit.itemEdit.seqnum)
            }
        }
        .navigationTitle("Words in Unit (Batch)")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarItems(leading: Button("Cancel", role: .cancel) {
            showBatch.toggle()
        }, trailing: Button("Done") {
        })
    }
}
