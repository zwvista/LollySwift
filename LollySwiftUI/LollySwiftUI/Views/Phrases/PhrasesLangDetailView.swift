//
//  PhrasesLangDetailView.swift
//  LollySwiftUI
//
//  Created by 趙偉 on 2022/12/24.
//

import SwiftUI

struct PhrasesLangDetailView: View {
    @StateObject var vmEdit: PhrasesLangDetailViewModel
    @Binding var showDetail: Bool
    var body: some View {
        NavigationStack {
            Form {
                HStack {
                    Text("id:")
                    Spacer()
                    Text(vmEdit.itemEdit.id)
                }
                HStack {
                    Text("phrase:")
                    Spacer()
                    TextField("", text: $vmEdit.itemEdit.phrase)
                }
                HStack {
                    Text("translation:")
                    Spacer()
                    TextField("", text: $vmEdit.itemEdit.translation)
                }
            }
            .navigationTitle("Phrases in Language (Edit)")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: Button("Cancel", role: .cancel) {
                showDetail.toggle()
            }, trailing: Button("Done") {
                Task {
                    await vmEdit.onOK()
                    showDetail.toggle()
                }
            }.disabled(!vmEdit.isOKEnabled))
        }
    }
}
