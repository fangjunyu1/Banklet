//
//  ActivityView.swift
//  piglet
//
//  Created by 方君宇 on 2025/11/1.
//

import SwiftUI

struct ActivityView: View {
    @Environment(AppStorageManager.self) var appStorage
    @Environment(SoundManager.self) var soundManager
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var activityVM: ActivityViewModel
    @State private var activitySheet = false
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            // Tab切换列表
            ActivityTabView()
                .onChange(of: activityVM.tab) { oldValue, newValue in
                    // 振动
                    HapticManager.shared.selectionChanged()
                    if appStorage.isActivityMusic {
                        activityVM.playMusicForCurrentTab(for: activityVM.tab)
                    }
                }
            Spacer().frame(height:20)
            Button(action: {
                activitySheet.toggle()
                // 振动
                HapticManager.shared.selectionChanged()
            }, label: {
                Text("Participate")
                    .modifier(ButtonModifier())
            })
            .sheet(isPresented: $activitySheet) {
                ActivitySheetView()
                    .environment(activityVM)
            }
            Spacer()
        }
        .navigationTitle("Activity")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ActivityMusicView()
            }
        }
        .background {
            ActivityViewBackground(activityTab: $activityVM.tab)
        }
        .environment(activityVM)
    }
}

private struct ActivityTabView: View {
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var activity: ActivityViewModel
    let imgHeight: CGFloat = 380
    let imgWidth: CGFloat = 280
    var TabHeight: CGFloat { imgHeight + 60 }
    
    var body: some View {
        let imgOpacity = colorScheme == .light ? 1 : 0.8
        TabView(selection: $activity.tab) {
            ForEach(ActivityTab.allCases) { item in
                Image(item.image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: imgWidth, height: imgHeight)
                    .cornerRadius(30)
                    .shadow(radius: 1)
                    .overlay { ActivityTabTextView(item: item)}
                    .offset(y: -15)
                    .tag(item)
                    .opacity(imgOpacity)
            }
        }
        .tabViewStyle(.page) // 隐藏分页指示器
        .frame(height: TabHeight)
    }
}

private struct ActivityTabTextView: View {
    var item: ActivityTab
    var body: some View {
        HStack {
            VStack {
                Spacer()
                VStack(alignment: .leading,spacing: 10) {
                    Text(LocalizedStringKey(item.title))
                        .font(.title2)
                        .fontWeight(.bold)
                    Text(LocalizedStringKey(item.description))
                        .font(.footnote)
                }
                .foregroundColor(.white)
                .padding(20)
                .background {
                    Rectangle()
                        .scale(0.5)
                        .foregroundColor(Color.black)
                        .blur(radius: 30)
                }
            }
            Spacer()
        }
    }
}

private struct ActivityViewBackground: View {
    @Binding var activityTab:ActivityTab
    var body: some View {
        switch activityTab {
        case .LifePiggy:
            Image("life0")
                .ActivityBgView()
        case .LifeFund:
            Image("life1")
                .ActivityBgView()
        }
    }
}

extension Image {
    func ActivityBgView() -> some View{
        self
            .resizable()
            .scaledToFill()
            .blur(radius: 20)
            .opacity(0.3)
            .ignoresSafeArea()
    }
}

#Preview {
    NavigationStack {
        ActivityView()
            .environment(AppStorageManager.shared)
            .environment(SoundManager.shared)
            .environment(ActivityViewModel())
            .environment(\.locale, .init(identifier: "ta"))
    }
}
