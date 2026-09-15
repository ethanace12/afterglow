import SwiftUI

private enum AppTab: String, CaseIterable {
    case today = "Today", collection = "Collection", studio = "Studio"
    var symbol: String {
        switch self { case .today: "sun.max"; case .collection: "square.stack"; case .studio: "slider.horizontal.3" }
    }
}

struct EditorRequest: Identifiable {
    let id = UUID()
    var style: CoverStyle = .editorial
}

struct RootView: View {
    @Environment(CoverCollection.self) private var collection
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var membership = MembershipStore()
    @State private var tab: AppTab = .today
    @State private var editor: EditorRequest?
    @State private var selectedCover: LifeCover?
    @State private var pendingCover: LifeCover?
    @State private var showingPlus = false
    @State private var showingSettings = false
    @State private var showingEditions = false
    @Namespace private var tabAnimation

    var body: some View {
        ZStack {
            PaperBackground()
            VStack(spacing: 0) {
                header
                ScrollView {
                    Group {
                        switch tab {
                        case .today: today
                        case .collection: library
                        case .studio: studio
                        }
                    }
                    .padding(.top, 16).padding(.bottom, 26)
                    .transition(.opacity)
                }
                .scrollIndicators(.hidden)
                tabBar
            }
        }
        .foregroundStyle(Palette.ink)
        .environment(membership)
        .sheet(item: $editor, onDismiss: {
            if let cover = pendingCover { selectedCover = cover; pendingCover = nil }
        }) { request in
            EditorView(initialStyle: request.style) { saved in
                pendingCover = saved
                editor = nil
                tab = .collection
            }.environment(membership)
        }
        .sheet(item: $selectedCover) { cover in
            CoverDetailView(cover: cover).environment(membership)
        }
        .sheet(isPresented: $showingPlus) { PlusView().environment(membership) }
        .sheet(isPresented: $showingSettings) { SettingsView().environment(membership) }
        .sheet(isPresented: $showingEditions) { EditionsView().environment(membership) }
        .task { await membership.start() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await membership.refreshEntitlements() } }
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 9) {
            SunMark(size: 25)
            Text("afterglow").font(.system(size: 31, weight: .regular, design: .serif)).tracking(-1.4)
            Spacer()
            Button {
                selectionHaptic()
                showingPlus = true
            } label: {
                Text(membership.isPlus ? "PLUS MEMBER" : "GET PLUS")
                    .font(.system(size: 9, weight: .semibold)).tracking(1.3)
                    .padding(.horizontal, 13).frame(height: 34)
                    .overlay(Capsule().stroke(Palette.line, lineWidth: 1))
            }.buttonStyle(PressStyle()).accessibilityIdentifier("upgrade")
            Button { showingSettings = true } label: {
                Image(systemName: "line.3.horizontal").font(.system(size: 19)).frame(width: 40, height: 44)
            }.accessibilityLabel("Settings")
        }
        .padding(.leading, 25).padding(.trailing, 15).padding(.top, 8).padding(.bottom, 10)
        .background(Palette.paper)
    }

    private var today: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 11) {
                HStack {
                    Eyebrow(text: Date.now.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()))
                    Spacer()
                    Circle().fill(Palette.accent).frame(width: 5, height: 5)
                    Eyebrow(text: "Be here now")
                }
                Text("Your life.\nCover worthy.")
                    .font(.system(size: 39, weight: .regular, design: .serif))
                    .tracking(-1.8).lineSpacing(-5)
                Text("For the moments that feel like something.")
                    .font(.system(size: 13)).foregroundStyle(Palette.muted)
            }
            .padding(.horizontal, 26)

            Button { editor = EditorRequest() } label: {
                VStack(spacing: 0) {
                    CoverArtwork(cover: .inspiration, image: UIImage(named: "Lake"))
                        .frame(width: 234)
                        .rotationEffect(.degrees(-3))
                        .shadow(color: Palette.ink.opacity(0.18), radius: 13, x: 2, y: 13)
                        .padding(.top, 18).padding(.bottom, 22)
                    HStack {
                        Eyebrow(text: "01 / The everyday issue")
                        Spacer()
                        Image(systemName: "arrow.up.right").font(.system(size: 14))
                    }.padding(.horizontal, 18).padding(.bottom, 17)
                }
                .frame(maxWidth: .infinity)
                .background(Palette.olive.opacity(0.62), in: RoundedRectangle(cornerRadius: 6))
            }
            .buttonStyle(PressStyle()).accessibilityLabel("Make this cover yours")
            .padding(.horizontal, 25)

            VStack(spacing: 11) {
                PrimaryButton(title: "Create your cover", symbol: "plus") { editor = EditorRequest() }
                    .accessibilityIdentifier("createCover")
                Text("One photo. A few words. Entirely you.")
                    .font(.system(size: 11)).foregroundStyle(Palette.muted)
            }.padding(.horizontal, 25)

            VStack(alignment: .leading, spacing: 16) {
                Rectangle().fill(Palette.line).frame(height: 0.5)
                HStack(alignment: .top, spacing: 14) {
                    Image(systemName: "sparkle").font(.system(size: 20)).foregroundStyle(Palette.accent)
                    VStack(alignment: .leading, spacing: 6) {
                        Eyebrow(text: "A small invitation")
                        Text(dailyPrompt).font(.system(size: 20, design: .serif))
                        Text("You don’t need a big occasion. Just a little attention.")
                            .font(.system(size: 12)).foregroundStyle(Palette.muted).lineSpacing(3)
                    }
                }
            }.padding(.horizontal, 26).padding(.top, 4)
        }
    }

    private var dailyPrompt: String {
        let prompts = ["Find the light you almost walked past.", "Keep a moment you’d usually forget.", "What made you feel a little more alive?", "Make a cover for your kind of quiet.", "Notice something ordinary. Keep it.", "A place. A person. A feeling.", "What would today’s cover say?"]
        return prompts[(Calendar.current.ordinality(of: .day, in: .era, for: .now) ?? 0) % prompts.count]
    }

    private var library: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 10) {
                    Eyebrow(text: "The personal archive")
                    Text("Good days,\nkept close.").font(.system(size: 40, design: .serif)).tracking(-1.4)
                }
                Spacer()
                Text(String(format: "%02d", collection.covers.count)).font(.system(size: 42, weight: .light, design: .serif)).foregroundStyle(Palette.muted)
            }
            if collection.errorMessage == nil {
                Button { showingEditions = true } label: {
                    HStack(alignment: .center, spacing: 16) {
                        Image(systemName: "book.closed").font(.system(size: 28, weight: .light))
                            .frame(width: 46, height: 62)
                            .background(Palette.paper.opacity(0.12), in: RoundedRectangle(cornerRadius: 3))
                        VStack(alignment: .leading, spacing: 7) {
                            Text("MONTHLY EDITIONS").font(.caption2.monospaced()).tracking(1.5)
                            Text("Your month, in print.").font(.system(.title3, design: .serif))
                            Text(collection.covers.isEmpty ? "Discover your next ritual" : "Read it. Keep it. Share it.")
                                .font(.caption).opacity(0.8)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "arrow.up.right")
                    }.padding(20).frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(Palette.paper)
                        .background(Palette.ink, in: RoundedRectangle(cornerRadius: 6))
                }.buttonStyle(PressStyle()).accessibilityIdentifier("openEditions")
            }
            if let error = collection.errorMessage {
                Label(error, systemImage: "exclamationmark.circle").font(.callout).foregroundStyle(Palette.accent)
            } else if collection.covers.isEmpty {
                VStack(spacing: 22) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 2).fill(Palette.olive).frame(width: 175, height: 224).rotationEffect(.degrees(8))
                        Rectangle().fill(Color.white.opacity(0.7)).frame(width: 175, height: 224).rotationEffect(.degrees(-5))
                            .shadow(color: .black.opacity(0.06), radius: 12, y: 8)
                        VStack(spacing: 16) {
                            SunMark(size: 34)
                            Text("This is where\nyour story goes.").font(.system(size: 23, design: .serif)).multilineTextAlignment(.center)
                            Eyebrow(text: "Issue no. 01")
                        }
                    }.padding(.top, 48).padding(.bottom, 27)
                    Text("Your first issue is waiting.").font(.system(size: 24, design: .serif))
                    Text("Turn a photo into a little time capsule.\nEvery cover you make will live here.")
                        .font(.system(size: 14)).foregroundStyle(Palette.muted).multilineTextAlignment(.center).lineSpacing(4)
                    PrimaryButton(title: "Make your first cover", symbol: "plus") { editor = EditorRequest() }.padding(.top, 8)
                }.frame(maxWidth: .infinity)
            } else {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible())], spacing: 25) {
                    ForEach(collection.covers) { cover in
                        Button { selectedCover = cover } label: {
                            VStack(alignment: .leading, spacing: 10) {
                                CoverArtwork(cover: cover, image: collection.image(for: cover))
                                    .shadow(color: Palette.ink.opacity(0.1), radius: 8, y: 5)
                                Text(cover.title.replacingOccurrences(of: "\n", with: " ")).font(.system(size: 14, design: .serif)).lineLimit(1)
                                Eyebrow(text: cover.date.formatted(.dateTime.month(.abbreviated).day()))
                            }
                        }.buttonStyle(PressStyle()).accessibilityIdentifier("savedCover")
                    }
                }
                PrimaryButton(title: "Another day, another cover", symbol: "plus") { editor = EditorRequest() }
            }
        }.padding(.horizontal, 25)
    }

    private var studio: some View {
        VStack(alignment: .leading, spacing: 25) {
            VStack(alignment: .leading, spacing: 12) {
                Eyebrow(text: "The style collection")
                Text("Find your\npoint of view.").font(.system(size: 40, design: .serif)).tracking(-1.4)
                Text("Three distinct ways to tell your story.").font(.system(size: 13)).foregroundStyle(Palette.muted)
            }
            ForEach(CoverStyle.allCases) { style in
                Button { editor = EditorRequest(style: style) } label: {
                    HStack(spacing: 24) {
                        CoverArtwork(cover: LifeCover(title: style.sampleTitle, note: "A moment, made timeless.", mood: .slow, style: style, photoName: style.asset, isBundled: true), image: UIImage(named: style.asset))
                            .frame(width: 133).rotationEffect(.degrees(style == .postcard ? 3 : -3))
                            .shadow(color: .black.opacity(0.13), radius: 7, y: 6)
                        VStack(alignment: .leading, spacing: 12) {
                            Eyebrow(text: style == .editorial ? "The original · Free" : "Afterglow Plus", color: style == .editorial ? Palette.muted : Palette.accent)
                            Text(style.rawValue).font(.system(size: 25, design: .serif))
                            Text(style.subtitle).font(.system(size: 12)).foregroundStyle(Palette.muted)
                            Image(systemName: "arrow.up.right").padding(.top, 10)
                        }
                        Spacer(minLength: 0)
                    }.padding(22).frame(maxWidth: .infinity, alignment: .leading)
                        .background(Palette.olive.opacity(0.48), in: RoundedRectangle(cornerRadius: 6))
                }.buttonStyle(PressStyle())
            }
            Text("All styles can be previewed before upgrading.").font(.footnote).foregroundStyle(Palette.muted)
        }.padding(.horizontal, 25)
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.self) { item in
                Button {
                    selectionHaptic()
                    withAnimation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.9)) { tab = item }
                } label: {
                    VStack(spacing: 6) {
                        Image(systemName: item.symbol).font(.system(size: 20, weight: tab == item ? .medium : .regular))
                        Text(item.rawValue).font(.system(size: 10, weight: tab == item ? .semibold : .regular)).tracking(0.2)
                    }
                    .foregroundStyle(tab == item ? Palette.ink : Palette.muted)
                    .frame(maxWidth: .infinity).frame(height: 55)
                    .background {
                        if tab == item {
                            Capsule().fill(Palette.olive.opacity(0.6)).matchedGeometryEffect(id: "tab", in: tabAnimation)
                        }
                    }
                }.buttonStyle(PressStyle()).accessibilityAddTraits(tab == item ? .isSelected : [])
            }
        }
        .padding(.horizontal, 25).padding(.vertical, 9)
        .background(.regularMaterial)
    }
}
