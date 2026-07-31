import SwiftUI

struct SharedGroceryView: View {

    @StateObject private var viewModel = SharedGroceryViewModel()
    @State private var showShareSheet = false

    var body: some View {

        NavigationView {

            VStack(spacing: 0) {

                // ── Quick call banner ────────────────────────────────────────
                if !viewModel.partnerPhone.isEmpty {
                    quickCallBanner
                }

                // ── List ─────────────────────────────────────────────────────
                if viewModel.isLoading {

                    Spacer()
                    ProgressView("Loading shared list...")
                    Spacer()

                } else if viewModel.items.isEmpty {

                    emptyState

                } else {

                    List {

                        // Unchecked items
                        let unchecked = viewModel.items.filter { !$0.isChecked }
                        let checked   = viewModel.items.filter {  $0.isChecked }

                        if !unchecked.isEmpty {
                            Section(header: Text("To buy — \(unchecked.count)")) {
                                ForEach(unchecked) { item in
                                    itemRow(item)
                                }
                            }
                        }

                        if !checked.isEmpty {
                            Section(header: Text("In basket — \(checked.count)")) {
                                ForEach(checked) { item in
                                    itemRow(item)
                                }

                                Button(role: .destructive) {
                                    viewModel.clearChecked()
                                } label: {
                                    Label("Clear checked items", systemImage: "trash")
                                        .font(.caption)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }

                // ── Add new item ─────────────────────────────────────────────
                addItemBar
            }
            .navigationTitle("Shared List 🛒")
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {

                    // Share as message
                    ShareLink(
                        item: viewModel.shareText(),
                        subject: Text("Shopping list"),
                        message: Text("From Luna Guide")
                    ) {
                        Image(systemName: "square.and.arrow.up")
                    }

                    // Phone settings
                    Button {
                        viewModel.phoneEditText = viewModel.partnerPhone
                        viewModel.isEditingPhone = true
                    } label: {
                        Image(systemName: "phone.circle")
                    }
                }
            }
            .sheet(isPresented: $viewModel.isEditingPhone) {
                phoneEditSheet
            }
            .onAppear {
                viewModel.load()
            }
            .refreshable {
                viewModel.load()
            }
        }
    }

    // MARK: Quick call banner

    private var quickCallBanner: some View {

        Button {
            Haptics.medium()
            viewModel.callPartner()
        } label: {

            HStack(spacing: 12) {

                ZStack {
                    Circle()
                        .fill(Color.green.opacity(0.2))
                        .frame(width: 40, height: 40)
                    Image(systemName: "phone.fill")
                        .foregroundColor(.green)
                        .font(.title3)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Call partner")
                        .font(.subheadline)
                        .bold()
                        .foregroundColor(.primary)
                    Text(viewModel.partnerPhone)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Text("Tap to call")
                    .font(.caption2)
                    .foregroundColor(.secondary)

                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.green.opacity(0.07))
        }
        .buttonStyle(.plain)
    }

    // MARK: Item row

    private func itemRow(_ item: SharedGroceryItem) -> some View {

        HStack(spacing: 12) {

            // Checkbox
            Button {
                Haptics.light()
                viewModel.toggleCheck(item)
            } label: {
                Image(systemName: item.isChecked
                      ? "checkmark.circle.fill"
                      : "circle")
                .foregroundColor(item.isChecked ? .green : .secondary)
                .font(.title3)
            }
            .buttonStyle(.plain)

            // Name
            Text(item.name)
                .strikethrough(item.isChecked)
                .foregroundColor(item.isChecked ? .secondary : .primary)

            Spacer()

            // Who added it
            if item.addedBy == "partner" {
                Text("partner")
                    .font(.caption2)
                    .foregroundColor(LunaTheme.accent)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(LunaTheme.accent.opacity(0.1))
                    .cornerRadius(6)
            }
        }
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                viewModel.deleteItem(item)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    // MARK: Add item bar

    private var addItemBar: some View {

        HStack(spacing: 10) {

            TextField("Add item...", text: $viewModel.newItemText)
                .textFieldStyle(.roundedBorder)
                .onSubmit {
                    Haptics.light()
                    viewModel.addItem()
                }

            Button {
                Haptics.medium()
                viewModel.addItem()
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
                    .foregroundColor(LunaTheme.accent)
            }
            .disabled(viewModel.newItemText.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.bar)
    }

    // MARK: Empty state

    private var emptyState: some View {

        VStack(spacing: 16) {

            Spacer()

            Image(systemName: "cart")
                .font(.system(size: 48))
                .foregroundColor(.secondary)

            Text("The shared list is empty")
                .font(.headline)

            Text("Add items below — your partner will see them instantly.")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Spacer()
        }
    }

    // MARK: Phone edit sheet

    private var phoneEditSheet: some View {

        NavigationView {

            Form {

                Section(header: Text("Partner's phone number")) {

                    TextField("+43 660 123 4567", text: $viewModel.phoneEditText)
                        .keyboardType(.phonePad)

                    Text("Used for the quick call button. Stored only on your device and your partner's device — not shared with anyone else.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                if !viewModel.partnerPhone.isEmpty {
                    Section {
                        Button("Test call") {
                            viewModel.callPartner()
                        }
                        .foregroundColor(.green)
                    }
                }
            }
            .navigationTitle("Quick Call")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        viewModel.isEditingPhone = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Haptics.medium()
                        viewModel.savePhone()
                    }
                    .bold()
                }
            }
        }
    }
}
