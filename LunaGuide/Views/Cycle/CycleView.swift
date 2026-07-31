import SwiftUI

/// Simple placeholder list view, replaced by `CalendarView` in production navigation.
struct CycleView: View {

    var body: some View {

        NavigationView {

            VStack {

                Text("Cycle Calendar")
                    .font(.title)

                LazyVGrid(
                    columns: Array(
                        repeating: GridItem(.flexible()),
                        count: 7
                    )
                ) {
                    ForEach(1...30, id: \.self) { day in
                        Text("\(day)")
                            .frame(width: 40, height: 40)
                            .background(Color.gray.opacity(0.2))
                            .clipShape(Circle())
                    }
                }
            }
            .padding()
            .navigationTitle("Cycle")
        }
    }
}
