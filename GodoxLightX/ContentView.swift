import SwiftUI

struct ContentView: View {
    var body: some View {
		NavigationStack {
			Text("Hello, world!")
				.padding()
				.onAppear {
					
					let t = Task.init(name: "Run") {
						try run()
					}
					
				}
				.toolbar {
					Button {
						
					} label: {
						Image(systemName: "plus")
							.tint(.white)
					}
				}
		}
		.toolbarVerticalCompressionBehavior(.prefersTabBar)
    }
}

#Preview {
    ContentView()
}
