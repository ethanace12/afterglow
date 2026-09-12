import SwiftUI
import PhotosUI

struct EditorView: View {
    @Environment(CoverCollection.self) private var collection
    @Environment(MembershipStore.self) private var membership
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let initialStyle: CoverStyle
    var onSave: (LifeCover) -> Void
    @State private var style: CoverStyle = .editorial
    @State private var title = "A little\nmore alive."
    @State private var note = "Somewhere I wanted to stay."
    @State private var mood: Mood = .golden
    @State private var photo: UIImage?
    @State private var pickerItem: PhotosPickerItem?
    @State private var loadingPhoto = false
    @State private var saving = false
    @State private var showPlus = false
    @State private var error: String?
    @State private var date = Date.now
    @FocusState private var focused: Bool

    private var draft: LifeCover {
        LifeCover(title: title.isEmpty ? "Your story\nstarts here." : title, note: note, mood: mood, style: style, date: date, photoName: "")
    }
    private var isLocked: Bool { style != .editorial && !membership.isPlus }

    var body: some View {
        NavigationStack {
            ZStack {
                PaperBackground()
                ScrollView {
                    VStack(alignment: .leading, spacing: 23) {
                        HStack {
                            Spacer()
                            CoverArtwork(cover: draft, image: photo ?? UIImage(named: initialStyle.asset))
                                .frame(width: 218)
                                .shadow(color: .black.opacity(0.14), radius: 18, y: 12)
                                .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: style)
                            Spacer()
                        }.padding(.top, 12).padding(.bottom, 7)

                        PhotosPicker(selection: $pickerItem, matching: .images, photoLibrary: .shared()) {
                            HStack(spacing: 8) {
                                if loadingPhoto { ProgressView() } else { Image(systemName: "photo.badge.plus") }
                                Text(loadingPhoto ? "Opening photo…" : (photo == nil ? "Choose your photo" : "Change photo"))
                            }
                            .font(.system(size: 13, weight: .medium))
                            .frame(maxWidth: .infinity).frame(height: 47)
                            .background(.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Palette.line, lineWidth: 0.5))
                        }.disabled(loadingPhoto)

                        if photo == nil {
                            Button("Or try with this sample photo") {
                                photo = UIImage(named: initialStyle.asset)
                                selectionHaptic()
                            }
                            .font(.system(size: 12)).foregroundStyle(Palette.muted)
                            .frame(maxWidth: .infinity).accessibilityIdentifier("useSample")
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            Eyebrow(text: "Give it a headline")
                            TextField("A day worth remembering", text: $title, axis: .vertical)
                                .font(.system(size: 24, design: .serif)).lineLimit(2...3)
                                .focused($focused).accessibilityIdentifier("coverTitle")
                                .onChange(of: title) { _, newValue in if newValue.count > 70 { title = String(newValue.prefix(70)) } }
                            Divider()
                            TextField("Add a small detail…", text: $note, axis: .vertical)
                                .font(.system(size: 13)).lineLimit(1...2).focused($focused)
                                .onChange(of: note) { _, value in if value.count > 100 { note = String(value.prefix(100)) } }
                        }
                        VStack(alignment: .leading, spacing: 12) {
                            Eyebrow(text: "How did it feel?")
                            ScrollView(.horizontal) {
                                HStack(spacing: 8) {
                                    ForEach(Mood.allCases) { item in
                                        Button {
                                            selectionHaptic()
                                            withAnimation(reduceMotion ? nil : .snappy(duration: 0.25)) { mood = item }
                                        } label: {
                                            Label(item.rawValue, systemImage: item.symbol)
                                                .font(.system(size: 12)).padding(.horizontal, 14).frame(height: 42)
                                                .background(mood == item ? Palette.ink : Palette.olive.opacity(0.65), in: Capsule())
                                                .foregroundStyle(mood == item ? Palette.paper : Palette.ink)
                                        }.buttonStyle(PressStyle()).accessibilityAddTraits(mood == item ? .isSelected : [])
                                    }
                                }
                            }.scrollIndicators(.hidden)
                        }
                        VStack(alignment: .leading, spacing: 12) {
                            Eyebrow(text: "Make it your style")
                            HStack(spacing: 8) {
                                ForEach(CoverStyle.allCases) { item in
                                    Button {
                                        selectionHaptic()
                                        withAnimation(reduceMotion ? nil : .smooth(duration: 0.25)) { style = item }
                                    } label: {
                                        VStack(spacing: 7) {
                                            Text(item.rawValue.replacingOccurrences(of: "The ", with: ""))
                                                .font(.system(size: 14, design: .serif))
                                            Text(item == .editorial ? "FREE" : "PLUS").font(.system(size: 8, weight: .medium)).tracking(1)
                                        }
                                        .frame(maxWidth: .infinity).frame(height: 62)
                                        .background(style == item ? Palette.olive : Color.clear, in: RoundedRectangle(cornerRadius: 12))
                                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(style == item ? Palette.ink.opacity(0.5) : Palette.line, lineWidth: 0.7))
                                    }.buttonStyle(PressStyle()).accessibilityAddTraits(style == item ? .isSelected : [])
                                }
                            }
                        }
                    }.padding(.horizontal, 25).padding(.bottom, 20)
                }.scrollIndicators(.hidden).scrollDismissesKeyboard(.interactively)
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 8) {
                    PrimaryButton(title: saving ? "Keeping your moment…" : (isLocked ? "Unlock this style with Plus" : "Keep this moment"), symbol: isLocked ? "sparkles" : "arrow.right") {
                        focused = false
                        if isLocked { showPlus = true } else { save() }
                    }
                    .disabled(saving || loadingPhoto || (!isLocked && (photo == nil || title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)))
                    .opacity(!isLocked && photo == nil ? 0.5 : 1)
                    .accessibilityIdentifier("saveCover")
                    Text(isLocked ? "Preview freely. Upgrade when it feels right." : "Saved privately on this iPhone.")
                        .font(.system(size: 10)).foregroundStyle(Palette.muted)
                }.padding(.horizontal, 25).padding(.top, 12).padding(.bottom, 8).background(.regularMaterial)
            }
            .navigationTitle("Your next issue").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() }.font(.system(size: 14)) }
                ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Done") { focused = false } }
            }
        }
        .presentationDragIndicator(.visible)
        .onAppear { style = initialStyle; title = initialStyle.sampleTitle }
        .task(id: pickerItem) { await loadPhoto() }
        .sheet(isPresented: $showPlus) { PlusView() }
        .alert("Couldn’t finish that", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
            Button("OK", role: .cancel) { error = nil }
        } message: { Text(error ?? "Please try again.") }
    }

    private func loadPhoto() async {
        guard let pickerItem else { return }
        loadingPhoto = true
        defer { loadingPhoto = false }
        do {
            guard let data = try await pickerItem.loadTransferable(type: Data.self) else { throw CocoaError(.fileReadCorruptFile) }
            let loaded = await Task.detached(priority: .userInitiated) { downsamplePhoto(data) }.value
            guard !Task.isCancelled else { return }
            guard let loaded else { throw CocoaError(.fileReadCorruptFile) }
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) { photo = loaded }
        } catch {
            if !Task.isCancelled { self.error = "This photo couldn’t be opened. Please choose another photo." }
        }
    }

    private func save() {
        guard let photo, !saving, !isLocked else { return }
        saving = true
        do {
            let cover = try collection.save(title: title, note: note, mood: mood, style: style, image: photo)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            onSave(cover)
        } catch {
            self.error = "Your cover couldn’t be saved. Check the available storage on your iPhone and try again."
        }
        saving = false
    }
}

struct CoverDetailView: View {
    @Environment(CoverCollection.self) private var collection
    @Environment(MembershipStore.self) private var membership
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let cover: LifeCover
    @State private var appeared = false
    @State private var shareImage: ShareImage?
    @State private var confirmingDelete = false
    @State private var error: String?
    @State private var tilt = CGSize.zero

    var body: some View {
        NavigationStack {
            ZStack {
                PaperBackground()
                ScrollView {
                    VStack(spacing: 24) {
                        Eyebrow(text: "A moment, made timeless")
                        CoverArtwork(cover: cover, image: collection.image(for: cover))
                            .frame(maxWidth: 320)
                            .rotation3DEffect(.degrees(reduceMotion ? 0 : Double(tilt.width / 22)), axis: (x: 0, y: 1, z: 0))
                            .rotation3DEffect(.degrees(reduceMotion ? 0 : Double(-tilt.height / 22)), axis: (x: 1, y: 0, z: 0))
                            .scaleEffect(appeared || reduceMotion ? 1 : 0.92)
                            .opacity(appeared ? 1 : 0)
                            .shadow(color: Palette.ink.opacity(0.19), radius: 22, x: 0, y: 15)
                            .gesture(DragGesture(minimumDistance: 8).onChanged { tilt = $0.translation }.onEnded { _ in
                                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) { tilt = .zero }
                            })
                        VStack(spacing: 8) {
                            Text("That’s a keeper.").font(.system(size: 32, design: .serif)).tracking(-0.7)
                            Text(cover.date.formatted(date: .abbreviated, time: .omitted) + "  ·  " + cover.mood.rawValue)
                                .font(.system(size: 12)).foregroundStyle(Palette.muted)
                        }
                        PrimaryButton(title: "Share your cover", symbol: "square.and.arrow.up") { renderShare() }
                            .accessibilityIdentifier("shareCover")
                        Text(membership.isPlus ? "2160 px export · Made for the big picture" : "1080 px export · Ready for your favorite places")
                            .font(.system(size: 10)).foregroundStyle(Palette.muted)
                    }.padding(27)
                }.scrollIndicators(.hidden)
            }
            .navigationTitle("The finished issue").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Done") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { confirmingDelete = true } label: { Image(systemName: "trash") }.accessibilityLabel("Delete cover")
                }
            }
        }
        .task { withAnimation(reduceMotion ? .linear(duration: 0.1) : .spring(response: 0.65, dampingFraction: 0.82)) { appeared = true } }
        .sheet(item: $shareImage) { item in ActivitySheet(image: item.image) }
        .alert("Delete this cover from your collection?", isPresented: $confirmingDelete) {
            Button("Cancel", role: .cancel) { }
            Button("Delete cover", role: .destructive) {
                do { try collection.delete(cover); dismiss() }
                catch { self.error = "Your cover couldn’t be deleted. Please try again." }
            }
            .accessibilityIdentifier("confirmDeleteCover")
        } message: { Text("Your original photo will stay in your photo library.") }
        .alert("Something went wrong", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
            Button("OK", role: .cancel) { error = nil }
        } message: { Text(error ?? "Please try again.") }
    }

    private func renderShare() {
        guard let photo = collection.image(for: cover) else { error = "The photo for this cover couldn’t be found."; return }
        let renderer = ImageRenderer(content: CoverArtwork(cover: cover, image: photo).frame(width: 360, height: 360 / 0.77))
        renderer.scale = membership.isPlus ? 6 : 3
        guard let rendered = renderer.uiImage else { error = "Your cover couldn’t be exported. Please try again."; return }
        shareImage = ShareImage(image: rendered)
        selectionHaptic()
    }
}

struct ShareImage: Identifiable { let id = UUID(); let image: UIImage }
struct ActivitySheet: UIViewControllerRepresentable {
    let image: UIImage
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [image], applicationActivities: nil)
    }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
