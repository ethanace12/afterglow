import SwiftUI

/// Editions are derived from the collection, so edits and deletions never leave stale copies.
struct CoverEdition: Identifiable {
    let month: Date
    let covers: [LifeCover]
    var id: Date { month }
    var title: String { month.formatted(.dateTime.month(.wide)) }
    var year: String { month.formatted(.dateTime.year()) }
    var highlights: [LifeCover] { Array(covers.suffix(6)) }
    var moods: [(mood: Mood, count: Int)] {
        Mood.allCases.compactMap { mood in
            let count = covers.filter { $0.mood == mood }.count
            return count == 0 ? nil : (mood, count)
        }
    }

    static func make(from covers: [LifeCover], calendar: Calendar = .current) -> [CoverEdition] {
        let grouped = Dictionary(grouping: covers) { cover in
            calendar.dateInterval(of: .month, for: cover.date)?.start ?? cover.date
        }
        return grouped.map { month, covers in
            CoverEdition(month: month, covers: covers.sorted {
                $0.date == $1.date ? $0.id.uuidString < $1.id.uuidString : $0.date < $1.date
            })
        }.sorted { $0.month > $1.month }
    }

    static var sample: CoverEdition {
        let covers = CoverStyle.allCases.enumerated().map { index, style in
            LifeCover(title: style.sampleTitle, note: "The little things became the whole story.",
                      mood: [.golden, .slow, .wild][index], style: style,
                      photoName: style.asset, isBundled: true)
        }
        return make(from: covers)[0]
    }
}

struct EditionsView: View {
    @Environment(CoverCollection.self) private var collection
    @Environment(MembershipStore.self) private var membership
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selectedMonth: Date?
    @State private var reading = false
    @State private var shareImage: ShareImage?
    @State private var error: String?
    @State private var exporting = false

    private var editions: [CoverEdition] { CoverEdition.make(from: collection.covers) }
    private var isSample: Bool { editions.isEmpty }
    private var selected: CoverEdition {
        editions.first { $0.id == selectedMonth } ?? editions.first ?? .sample
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Eyebrow(text: isSample ? "A preview of your next ritual" : "Your life, collected")
                        Text("The days became\na story.")
                            .font(.system(.largeTitle, design: .serif)).tracking(-1.2)
                        Text(isSample ? "Save your first cover and your monthly edition begins. This sample shows what’s waiting."
                             : "Every month, a personal edition. Made from the moments you chose to keep.")
                            .font(.subheadline).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if editions.count > 1 { monthPicker }
                    EditionPoster(edition: selected, image: { collection.thumbnail(for: $0, maxPixelSize: 900) })
                        .aspectRatio(0.75, contentMode: .fit)
                        .shadow(color: Palette.ink.opacity(0.14), radius: 14, x: 0, y: 9)
                        .id(selected.id)
                        .transition(.opacity)
                        .accessibilityIdentifier("editionPoster")
                    if isSample {
                        Label("Sample edition · Your photos stay on your device", systemImage: "lock")
                            .font(.footnote).foregroundStyle(Palette.muted)
                        PrimaryButton(title: "Start with your first cover", symbol: "arrow.left") { dismiss() }
                    } else {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack(alignment: .firstTextBaseline) {
                                Text("\(selected.covers.count) \(selected.covers.count == 1 ? "moment" : "moments") kept")
                                    .font(.system(.title2, design: .serif))
                                Spacer()
                                Text(selected.year).font(.caption.monospaced()).foregroundStyle(Palette.muted)
                            }
                            moodRibbon
                            Text(selected.covers.count > 6
                                 ? "The poster features your six latest covers. Read the edition to revisit every moment."
                                 : "Your covers, together in one keepsake. Read them in the order you made them.")
                                .font(.footnote).foregroundStyle(Palette.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        PrimaryButton(title: "Read this edition", symbol: "book.pages") { reading = true }
                            .accessibilityIdentifier("readEdition")
                        Button { export() } label: {
                            HStack {
                                Text(exporting ? "Preparing your poster…" : "Share edition poster")
                                Spacer()
                                if exporting { ProgressView() }
                                else { Image(systemName: "square.and.arrow.up") }
                            }.font(.subheadline.weight(.medium)).padding(18)
                                .frame(maxWidth: .infinity, minHeight: 56)
                                .overlay(RoundedRectangle(cornerRadius: 18).stroke(Palette.ink, lineWidth: 1))
                        }.buttonStyle(PressStyle()).disabled(exporting)
                            .accessibilityIdentifier("shareEdition")
                        Text(membership.isPlus ? "2160 × 2880 px · Included with Plus" : "1080 × 1440 px · Included with Free")
                            .font(.caption).foregroundStyle(Palette.muted)
                    }
                }.padding(24)
            }
            .background(Palette.olive.opacity(0.35))
            .foregroundStyle(Palette.ink)
            .navigationTitle("Monthly Editions")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }.accessibilityIdentifier("closeEditions")
                }
            }
        }
        .sheet(isPresented: $reading) { EditionReader(edition: selected) }
        .sheet(item: $shareImage) { ActivitySheet(image: $0.image) }
        .alert("Couldn’t share this edition", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
            Button("OK", role: .cancel) { error = nil }
        } message: { Text(error ?? "Please try again.") }
    }

    private var monthPicker: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 10) {
                ForEach(editions) { edition in
                    Button {
                        selectionHaptic()
                        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { selectedMonth = edition.id }
                    } label: {
                        Text(edition.month.formatted(.dateTime.month(.abbreviated).year()))
                            .font(.subheadline.weight(.medium)).padding(.horizontal, 17).padding(.vertical, 13)
                            .foregroundStyle(edition.id == selected.id ? Palette.paper : Palette.ink)
                            .background(edition.id == selected.id ? Palette.ink : Palette.paper, in: Capsule())
                    }.buttonStyle(PressStyle())
                        .accessibilityAddTraits(edition.id == selected.id ? .isSelected : [])
                }
            }
        }.scrollIndicators(.hidden)
    }

    private var moodRibbon: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("THE FEELING OF THIS MONTH").font(.caption2.monospaced()).tracking(1.5)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 14) { moodLabels }
                VStack(alignment: .leading, spacing: 10) { moodLabels }
            }
        }
    }

    private var moodLabels: some View {
        ForEach(selected.moods, id: \.mood) { item in
            Label("\(item.mood.rawValue) · \(item.count)", systemImage: item.mood.symbol)
                .font(.caption).foregroundStyle(Palette.muted).fixedSize()
        }
    }

    @MainActor private func export() {
        guard !exporting, !isSample else { return }
        exporting = true
        // Resolve just the six poster photographs once, rather than decoding during layout.
        let edition = selected
        Task { @MainActor in
            defer { exporting = false }
            await Task.yield()
            var photos: [UUID: UIImage] = [:]
            let maximumPixels = edition.highlights.count == 1 && membership.isPlus ? 2160 : 1080
            for cover in edition.highlights {
                guard let photo = collection.thumbnail(for: cover, maxPixelSize: maximumPixels) else {
                    error = "A photo in this edition is missing. Your collection has not been changed."
                    return
                }
                photos[cover.id] = photo
            }
            let renderer = ImageRenderer(content: EditionPoster(edition: edition, image: { photos[$0.id] })
                .frame(width: 360, height: 480).environment(\.colorScheme, .light))
            renderer.scale = membership.isPlus ? 6 : 3
            renderer.isOpaque = true
            guard let rendered = renderer.uiImage else {
                error = "The poster couldn’t be prepared. Please try again."
                return
            }
            shareImage = ShareImage(image: rendered)
            selectionHaptic()
        }
    }
}

/// A fixed print composition; the surrounding app controls support Dynamic Type independently.
struct EditionPoster: View {
    let edition: CoverEdition
    let image: (LifeCover) -> UIImage?

    var body: some View {
        GeometryReader { geometry in
            let scale = geometry.size.width / 360
            VStack(spacing: 12 * scale) {
                VStack(alignment: .leading, spacing: 5 * scale) {
                    HStack {
                        Text("AFTERGLOW / MONTHLY EDITIONS")
                        Spacer()
                        Image(systemName: "sun.max")
                    }.font(.system(size: 8 * scale, weight: .medium, design: .monospaced)).tracking(scale)
                    HStack(alignment: .firstTextBaseline) {
                        Text(edition.title).font(.system(size: 41 * scale, design: .serif)).tracking(-1.8 * scale)
                            .lineLimit(1).minimumScaleFactor(0.55)
                        Spacer(minLength: 5)
                        Text(edition.year).font(.system(size: 13 * scale, design: .monospaced))
                    }
                    Rectangle().fill(Palette.ink).frame(height: scale)
                }.frame(height: 76 * scale)
                coverGrid(scale: scale)
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 3 * scale) {
                        Text("THE LITTLE THINGS WERE THE BIG THINGS.")
                        Text("\(edition.covers.count) \(edition.covers.count == 1 ? "MOMENT" : "MOMENTS") / \(edition.moods.count) \(edition.moods.count == 1 ? "MOOD" : "MOODS")")
                            .foregroundStyle(Palette.muted)
                    }
                    Spacer()
                    Text("Life, well noticed.").font(.system(size: 10 * scale, design: .serif)).italic()
                }.font(.system(size: 6 * scale, weight: .medium, design: .monospaced))
                    .frame(height: 24 * scale)
            }.padding(22 * scale)
                .frame(width: geometry.size.width, height: geometry.size.height)
                .foregroundStyle(Palette.ink).background(Palette.paper)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(edition.title) \(edition.year) edition poster. \(edition.highlights.count) featured covers from \(edition.covers.count) saved moments.")
    }

    private func coverGrid(scale: CGFloat) -> some View {
        GeometryReader { geometry in
            let covers = edition.highlights
            let columns = covers.count == 1 ? 1 : (covers.count > 4 ? 3 : 2)
            let rows = max(1, (covers.count + columns - 1) / columns)
            let gap = 12 * scale
            let width = min((geometry.size.width - CGFloat(columns - 1) * gap) / CGFloat(columns),
                            (geometry.size.height - CGFloat(rows - 1) * gap) / CGFloat(rows) * 0.77)
            VStack(spacing: gap) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(spacing: gap) {
                        ForEach(Array(covers.dropFirst(row * columns).prefix(columns))) { cover in
                            CoverArtwork(cover: cover, image: image(cover)).frame(width: max(0, width))
                        }
                    }
                }
            }.frame(width: geometry.size.width, height: geometry.size.height)
        }
    }
}

struct EditionReader: View {
    let edition: CoverEdition
    @Environment(CoverCollection.self) private var collection
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                TabView(selection: $page) {
                    ForEach(Array(edition.covers.enumerated()), id: \.element.id) { index, cover in
                        ScrollView {
                            VStack(alignment: .leading, spacing: 20) {
                                Eyebrow(text: cover.date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()))
                                CoverArtwork(cover: cover, image: abs(index - page) <= 1
                                             ? collection.thumbnail(for: cover, maxPixelSize: 1400) : nil)
                                    .shadow(color: Palette.ink.opacity(0.16), radius: 12, y: 8)
                                Label(cover.mood.rawValue, systemImage: cover.mood.symbol)
                                    .font(.subheadline).foregroundStyle(Palette.muted)
                                Text(cover.title).font(.system(.title, design: .serif))
                                if !cover.note.isEmpty { Text(cover.note).font(.body).foregroundStyle(Palette.muted) }
                            }.padding(26).frame(maxWidth: 500)
                        }.tag(index)
                    }
                }.tabViewStyle(.page(indexDisplayMode: .never)).accessibilityIdentifier("editionPages")
                HStack {
                    pageButton("Previous moment", symbol: "arrow.left", delta: -1)
                    Spacer()
                    Text("\(page + 1) / \(edition.covers.count)").font(.subheadline.monospacedDigit())
                        .accessibilityLabel("Moment \(page + 1) of \(edition.covers.count)")
                        .accessibilityIdentifier("editionPageNumber")
                    Spacer()
                    pageButton("Next moment", symbol: "arrow.right", delta: 1)
                }.padding(.horizontal, 24).padding(.vertical, 10).background(Palette.paper)
            }
            .background(Palette.paper).foregroundStyle(Palette.ink)
            .navigationTitle("\(edition.title) · \(edition.year)").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }.accessibilityIdentifier("closeEditionReader")
                }
            }
        }
    }

    private func pageButton(_ title: String, symbol: String, delta: Int) -> some View {
        Button {
            selectionHaptic()
            withAnimation(reduceMotion ? nil : .spring(response: 0.4, dampingFraction: 1)) { page += delta }
        } label: {
            Image(systemName: symbol).frame(width: 48, height: 44)
                .background(Palette.olive, in: Capsule())
        }.accessibilityLabel(title)
            .disabled(!(edition.covers.indices.contains(page + delta)))
            .opacity(edition.covers.indices.contains(page + delta) ? 1 : 0.35)
    }
}
