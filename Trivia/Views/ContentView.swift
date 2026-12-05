import SwiftUI

/// Collects the category, difficulty, type, and question count before starting a round.
///
/// - Author: Stefan Bayne
/// - Since: 2026-10-29
struct ContentView: View {
    @StateObject private var categoryStore = CategoryStore()
    @State private var questionCount = "30"
    @State private var selectedCategoryID: Int?
    @State private var questionType = TriviaSettings.QuestionType.any
    @State private var difficulty = TriviaSettings.Difficulty.medium
    @State private var categoryLoadID = UUID()
    @State private var showsCategories = false
    @FocusState private var isEditingCount: Bool
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .largeTitle) private var countFieldWidth: CGFloat = 116
    @ScaledMetric(relativeTo: .subheadline) private var countFieldAccessoryInset: CGFloat = 36
    @ScaledMetric(relativeTo: .subheadline) private var countPresetWidth: CGFloat = 48
    @ScaledMetric(relativeTo: .subheadline) private var formatTileWidth: CGFloat = 94
    @ScaledMetric(relativeTo: .subheadline) private var difficultyTileWidth: CGFloat = 70

    private var settings: TriviaSettings? {
        guard let count = TriviaSettings.questionCount(from: questionCount) else { return nil }
        return TriviaSettings(
            questionCount: count,
            category: categoryStore.categories.first { $0.id == selectedCategoryID },
            questionType: questionType,
            difficulty: difficulty
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    countCard

                    VStack(alignment: .leading, spacing: 16) {
                        Text("Pick a topic").font(.headline).accessibilityAddTraits(.isHeader)
                        Button {
                            isEditingCount = false
                            showsCategories = true
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: "square.grid.2x2.fill")
                                    .font(.title3)
                                    .foregroundStyle(TriviaTheme.highlight)
                                    .frame(width: 46, height: 46)
                                    .background(TriviaTheme.accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
                                Text(settings?.category?.name ?? "All categories")
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                    .multilineTextAlignment(.leading)
                                Spacer(minLength: 0)
                                Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.secondary)
                            }
                            .triviaCard()
                        }
                        .buttonStyle(.plain)
                        if categoryStore.isLoading {
                            ProgressView("Finding topics…").font(.caption)
                        } else if let message = categoryStore.errorMessage {
                            Text(message).font(.caption).foregroundStyle(.secondary)
                            Button("Retry categories") { categoryLoadID = UUID() }.font(.caption.weight(.semibold))
                        }
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        Text("Choose a format").font(.headline).accessibilityAddTraits(.isHeader)
                        setupGrid(columns: TriviaSettings.QuestionType.allCases.count, minimum: formatTileWidth, spacing: 10) {
                            ForEach(TriviaSettings.QuestionType.allCases) { type in
                                Button { questionType = type } label: {
                                    VStack(spacing: 10) {
                                        Image(systemName: type == .any ? "shuffle" : type == .multipleChoice ? "list.bullet" : "checkmark.circle")
                                            .font(.title3.weight(.medium))
                                        Text(type == .any ? "Mixed" : type == .multipleChoice ? "Choices" : "True / false")
                                            .font(.subheadline.weight(.semibold))
                                            .multilineTextAlignment(.center)
                                    }
                                    .padding(.horizontal, 8)
                                    .frame(maxWidth: .infinity, minHeight: 78)
                                    .padding(.vertical, 8)
                                    .foregroundStyle(questionType == type ? .white : Color.primary)
                                    .background(questionType == type ? TriviaTheme.accent : TriviaTheme.surface, in: RoundedRectangle(cornerRadius: 20))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(type.title)
                                .accessibilityAddTraits(questionType == type ? .isSelected : [])
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        Text("Set the challenge").font(.headline).accessibilityAddTraits(.isHeader)
                        setupGrid(columns: TriviaSettings.Difficulty.allCases.count, minimum: difficultyTileWidth, spacing: 8) {
                            ForEach(TriviaSettings.Difficulty.allCases) { level in
                                Button { difficulty = level } label: {
                                    Text(level == .any ? "Any" : level.title)
                                        .font(.subheadline.weight(.semibold))
                                        .multilineTextAlignment(.center)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 8)
                                        .frame(maxWidth: .infinity, minHeight: 46)
                                        .foregroundStyle(difficulty == level ? TriviaTheme.highlight : Color.secondary)
                                        .background(difficulty == level ? TriviaTheme.accent.opacity(0.12) : TriviaTheme.surface, in: Capsule())
                                        .overlay(Capsule().stroke(difficulty == level ? TriviaTheme.accent : .clear, lineWidth: 1.5))
                                }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(difficulty == level ? .isSelected : [])
                            }
                        }
                    }
                }
                .frame(maxWidth: 600)
                .padding(24)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(TriviaTheme.background.ignoresSafeArea())
            .navigationTitle("Trivia")
            .navigationBarTitleDisplayMode(.inline)
            .safeAreaInset(edge: .bottom) {
                NavigationLink(value: settings ?? TriviaSettings()) {
                    PrimaryButton(text: "Let's play", background: settings == nil ? .gray : TriviaTheme.accent)
                }
                .disabled(settings == nil)
                .frame(maxWidth: 600)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(TriviaTheme.background)
            }
            .navigationDestination(for: TriviaSettings.self) { settings in
                TriviaView(settings: settings)
            }
            .sheet(isPresented: $showsCategories) {
                CategoryPicker(categories: categoryStore.categories, selection: $selectedCategoryID)
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { isEditingCount = false }
                }
            }
            .task(id: categoryLoadID) { await categoryStore.loadCategories() }
        }
        .tint(TriviaTheme.highlight)
    }

    private var countCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            countHeaderLayout {
                Text("Round length")
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                    .frame(maxWidth: .infinity, alignment: .leading)
                countField
            }
            setupGrid(columns: countPresets.count, minimum: countPresetWidth, spacing: 8) {
                ForEach(countPresets, id: \.self) { count in
                    Button {
                        questionCount = String(count)
                        isEditingCount = false
                    } label: {
                        Text("\(count)")
                            .font(.subheadline.weight(.semibold).monospacedDigit())
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .foregroundStyle(Int(questionCount) == count ? TriviaTheme.ink : .white.opacity(0.8))
                            .background(Int(questionCount) == count ? TriviaTheme.lime : .white.opacity(0.08), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(count) questions")
                    .accessibilityAddTraits(Int(questionCount) == count ? .isSelected : [])
                }
            }
            Text(settings == nil ? "Enter a whole number from 1 to 50." : "Custom count: 1 to 50 questions")
                .font(.caption2)
                .foregroundStyle(settings == nil ? TriviaTheme.lime : .white.opacity(0.65))
        }
        .padding(22)
        .foregroundStyle(.white)
        .background(TriviaTheme.ink, in: RoundedRectangle(cornerRadius: 28))
    }

    private var countHeaderLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
            : AnyLayout(HStackLayout(spacing: 12))
    }

    private var countField: some View {
        let shape = RoundedRectangle(cornerRadius: 14)
        return TextField("", text: $questionCount, prompt: Text("30").foregroundColor(TriviaTheme.lime.opacity(0.6)))
            .font(.system(.largeTitle, design: .rounded).weight(.bold).monospacedDigit())
            .keyboardType(.numberPad)
            .multilineTextAlignment(.trailing)
            .foregroundStyle(TriviaTheme.lime)
            .tint(TriviaTheme.lime)
            .focused($isEditingCount)
            .accessibilityLabel("Number of questions")
            .padding(.trailing, countFieldAccessoryInset)
            .padding(.leading, 12)
            .padding(.vertical, 4)
            .frame(minHeight: 48)
            .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? .infinity : countFieldWidth)
            .background(.white.opacity(0.08), in: shape)
            .overlay {
                shape.strokeBorder(TriviaTheme.lime.opacity(isEditingCount ? 1 : 0.5), lineWidth: 1)
                    .allowsHitTesting(false)
            }
            .overlay(alignment: .trailing) {
                Image(systemName: "pencil")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(TriviaTheme.lime)
                    .padding(.trailing, 12)
                    .accessibilityHidden(true)
                    .allowsHitTesting(false)
            }
            .contentShape(shape)
            .simultaneousGesture(TapGesture().onEnded { isEditingCount = true })
    }

    private var countPresets: [Int] { [10, 20, 30, 50] }

    @ViewBuilder
    private func setupGrid<Content: View>(
        columns: Int,
        minimum: CGFloat,
        spacing: CGFloat,
        @ViewBuilder content: () -> Content
    ) -> some View {
        let content = content()

        let grid = { (columnCount: Int) in
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: spacing), count: columnCount), spacing: spacing) {
                content
            }
        }

        if dynamicTypeSize.isAccessibilitySize {
            grid(1)
        } else {
            ViewThatFits(in: .horizontal) {
                grid(columns)
                    .frame(minWidth: CGFloat(columns) * minimum + CGFloat(columns - 1) * spacing)
                grid(2)
                    .frame(minWidth: 2 * minimum + spacing)
                grid(1)
            }
        }
    }
}

private struct CategoryPicker: View {
    let categories: [TriviaCategory]
    @Binding var selection: Int?
    @State private var search = ""
    @Environment(\.dismiss) private var dismiss

    private var filtered: [TriviaCategory] {
        categories.filter { search.isEmpty || $0.name.localizedCaseInsensitiveContains(search) }
    }

    var body: some View {
        NavigationStack {
            List {
                categoryRow("All categories", id: nil)
                ForEach(filtered) { category in categoryRow(category.name, id: category.id) }
                if filtered.isEmpty && !search.isEmpty {
                    Text("No matching topics. Try another search.").foregroundStyle(.secondary)
                }
            }
            .searchable(text: $search, prompt: "Search topics")
            .navigationTitle("Pick a topic")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
            .tint(TriviaTheme.highlight)
        }
    }

    private func categoryRow(_ name: String, id: Int?) -> some View {
        Button {
            selection = id
            dismiss()
        } label: {
            HStack {
                Text(name).foregroundStyle(.primary)
                Spacer()
                if selection == id { Image(systemName: "checkmark").foregroundStyle(TriviaTheme.highlight) }
            }
            .padding(.vertical, 8)
        }
        .accessibilityAddTraits(selection == id ? .isSelected : [])
    }
}
