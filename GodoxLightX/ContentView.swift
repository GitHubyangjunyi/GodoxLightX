import SwiftUI

struct ContentView: View {
    var body: some View {
        Text("Hello, world!")
            .padding()
			.onAppear {
				
				Task {
					try run()
				}
				
			}
    }
}

#Preview {
    ContentView()
}
