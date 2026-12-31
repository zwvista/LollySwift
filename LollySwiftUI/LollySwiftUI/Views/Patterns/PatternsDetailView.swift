//
//  PatternsDetailView.swift
//  LollySwiftUI
//
//  Created by 趙偉 on 2022/12/24.
//

import SwiftUI

struct PatternsDetailView: View {
    @State var item: MPattern
    @Binding var showDetail: Bool
    var body: some View {
        NavigationStack {
            Form {
                HStack {
                    Text("id:")
                    Spacer()
                    Text("\(item.id)")
                }
                HStack {
                    Text("pattern:")
                    Spacer()
                    TextField("pattern", text: $item.pattern)
                }
                HStack {
                    Text("tags:")
                    Spacer()
                    TextField("tags", text: $item.tags)
                }
                HStack {
                    Text("title:")
                    Spacer()
                    TextField("note", text: $item.title)
                }
                HStack {
                    Text("url:")
                    Spacer()
                    TextField("note", text: $item.url)
                }
            }
            .navigationTitle("Patterns in Language (Edit)")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: Button("Cancel", role: .cancel) {
                showDetail.toggle()
            })
        }
    }
}
