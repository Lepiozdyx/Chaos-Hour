import SwiftUI

struct TabBarView: View {
    @State private var selectedTab: Int = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            LabelView()
                .tabItem {
                    VStack {
                        Image(systemName: "waveform.circle.fill")
                            .font(.system(size: 24))
                        Text("Chaos")
                    }
                }
                .tag(0)
            
            SpinView()
                .tabItem {
                    VStack {
                        Image(systemName: "arrow.2.circlepath")
                            .font(.system(size: 24))
                        Text("Spin")
                    }
                }
                .tag(1)
            
            ArchiveView()
                .tabItem {
                    VStack {
                        Image(systemName: "square.stack.fill")
                            .font(.system(size: 24))
                        Text("Archive")
                    }
                }
                .tag(2)
        }
        .tint(Color(red: 0.6, green: 0.4, blue: 1.0))
    }
}
