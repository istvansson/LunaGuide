import SwiftUI

struct GroceryListView: View {

    var ingredients: [String]

    var body: some View {

        List {
            ForEach(ingredients, id: \.self) { item in
                Label(item, systemImage: "cart")
            }
        }
        .navigationTitle("Grocery List")
    }
}
