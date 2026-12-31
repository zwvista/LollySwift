//
//  LangBlogGroupsDetailView.swift
//  LollySwiftUI
//
//  Created by 趙偉 on 2022/12/24.
//

import SwiftUI

struct LangBlogGroupsDetailView: View {
    @State var item: MLangBlogGroup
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
                    Text("group:")
                    Spacer()
                    TextField("group", text: $item.groupname)
                }
            }
            .navigationTitle("Language Blog Groups(Detail)")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: Button("Cancel", role: .cancel) {
                showDetail.toggle()
            })
        }
    }
}
