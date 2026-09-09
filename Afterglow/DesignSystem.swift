import SwiftUI

// A restrained palette lets the photographs carry the color.
enum Palette {
    static let paper = Color(red: 0.96, green: 0.95, blue: 0.92)
    static let ink = Color(red: 0.16, green: 0.19, blue: 0.16)
    static let muted = Color(red: 0.43, green: 0.45, blue: 0.40)
    static let accent = Color(red: 0.80, green: 0.28, blue: 0.15)
    static let line = Color(red: 0.84, green: 0.84, blue: 0.79)
    static let olive = Color(red: 0.88, green: 0.89, blue: 0.82)
}

struct Eyebrow: View {
    let text: String
    var color: Color = Palette.muted
    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 9, weight: .semibold, design: .monospaced))
            .tracking(2)
            .foregroundStyle(color)
    }
}

struct SunMark: View {
    var size: CGFloat = 28
    var body: some View {
        Image(systemName: "sun.max.fill")
            .font(.system(size: size, weight: .regular))
            .foregroundStyle(Palette.accent)
            .accessibilityHidden(true)
    }
}

struct PressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.82 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.85), value: configuration.isPressed)
    }
}

struct PrimaryButton: View {
    let title: String
    var symbol = "arrow.up.right"
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack {
                Text(title).font(.system(.subheadline, weight: .medium))
                Spacer()
                Image(systemName: symbol).font(.system(size: 17, weight: .medium))
            }
            .padding(.horizontal, 23)
            .frame(minHeight: 56)
            .foregroundStyle(Palette.paper)
            .background(Palette.ink, in: RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(PressStyle())
    }
}

struct PaperBackground: View {
    var body: some View {
        Palette.paper.ignoresSafeArea()
    }
}

@MainActor func selectionHaptic() {
    UISelectionFeedbackGenerator().selectionChanged()
}

struct CoverArtwork: View {
    let cover: LifeCover
    let image: UIImage?
    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            ZStack {
                switch cover.style {
                case .editorial: editorial(width: w)
                case .postcard: postcard(width: w)
                case .film: film(width: w)
                }
            }
            .frame(width: w, height: proxy.size.height)
            .clipped()
        }
        .aspectRatio(0.77, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(cover.style.rawValue) cover: \(cover.title), \(cover.mood.rawValue). \(cover.note)")
    }

    private var photograph: some View {
        GeometryReader { geometry in
            if let image {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height).clipped()
            } else {
                Rectangle().fill(Palette.olive)
                    .overlay(Image(systemName: "photo").foregroundStyle(Palette.muted))
            }
        }
    }

    private func editorial(width w: CGFloat) -> some View {
        ZStack {
            photograph
            LinearGradient(colors: [.black.opacity(0.20), .clear, .black.opacity(0.62)], startPoint: .top, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .center) {
                    Text("AFTERGLOW").font(.system(size: w * 0.049, weight: .medium, design: .serif)).tracking(w * 0.012)
                    Spacer()
                    Image(systemName: "sun.max").font(.system(size: w * 0.052))
                }
                Rectangle().frame(height: 0.5).opacity(0.65).padding(.top, w * 0.031)
                HStack {
                    Text("THE EVERYDAY ISSUE")
                    Spacer()
                    Text(cover.date.formatted(.dateTime.month(.twoDigits).day(.twoDigits).year(.twoDigits)))
                }
                .font(.system(size: w * 0.019, weight: .medium, design: .monospaced))
                .tracking(w * 0.004).padding(.top, w * 0.025)
                Spacer()
                Text(cover.title)
                    .font(.system(size: w * 0.155, weight: .regular, design: .serif))
                    .tracking(-w * 0.006).lineSpacing(-w * 0.014)
                    .minimumScaleFactor(0.55).lineLimit(4)
                    .padding(.bottom, w * 0.039)
                Text(cover.note.isEmpty ? "An ordinary day. An extraordinary feeling." : cover.note)
                    .font(.system(size: w * 0.027)).lineLimit(3)
                    .padding(.bottom, w * 0.069)
                HStack {
                    Label(cover.mood.rawValue.uppercased(), systemImage: cover.mood.symbol)
                    Spacer()
                    Text("LIFE, WELL NOTICED.")
                }
                .font(.system(size: w * 0.022, weight: .medium, design: .monospaced)).tracking(w * 0.004)
            }
            .foregroundStyle(Color(red: 1, green: 0.98, blue: 0.91))
            .padding(w * 0.074)
        }
    }

    private func postcard(width w: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("a note from the present")
                Spacer()
                Image(systemName: "sun.max")
            }
            .font(.system(size: w * 0.025, design: .monospaced)).padding(.bottom, w * 0.06)
            photograph.frame(maxHeight: .infinity).clipped()
            Text(cover.title).font(.system(size: w * 0.094, design: .serif)).italic()
                .lineLimit(3).minimumScaleFactor(0.5).padding(.top, w * 0.06)
            if !cover.note.isEmpty {
                Text(cover.note).font(.system(size: w * 0.027)).lineLimit(2)
                    .padding(.top, w * 0.025)
            }
            HStack {
                Text(cover.mood.rawValue.uppercased())
                Spacer()
                Text("AFTERGLOW")
            }
            .font(.system(size: w * 0.021, design: .monospaced)).tracking(w * 0.004)
            .padding(.top, w * 0.04)
        }
        .padding(w * 0.065).foregroundStyle(Palette.ink).background(Color(red: 0.94, green: 0.91, blue: 0.82))
    }

    private func film(width w: CGFloat) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text("AG 400")
                Spacer()
                Text("\(cover.mood.rawValue.uppercased())  /  01")
            }
            .font(.system(size: w * 0.025, design: .monospaced)).foregroundStyle(.yellow.opacity(0.8))
            .padding(.horizontal, w * 0.07).frame(height: w * 0.12)
            ZStack(alignment: .bottomLeading) {
                photograph
                LinearGradient(colors: [.clear, .black.opacity(0.55)], startPoint: .center, endPoint: .bottom)
                VStack(alignment: .leading, spacing: w * 0.025) {
                    Text(cover.title).font(.system(size: w * 0.11, weight: .regular, design: .serif)).italic()
                        .lineLimit(4).minimumScaleFactor(0.5)
                    if !cover.note.isEmpty {
                        Text(cover.note).font(.system(size: w * 0.027)).lineLimit(3)
                    }
                }.foregroundStyle(.white).padding(w * 0.075)
            }
            HStack {
                Text("▸  A SCENE FROM YOUR LIFE")
                Spacer()
                Text("AFTERGLOW")
            }
            .font(.system(size: w * 0.019, design: .monospaced)).foregroundStyle(.white.opacity(0.7))
            .padding(.horizontal, w * 0.07).frame(height: w * 0.12)
        }.background(Color(red: 0.10, green: 0.12, blue: 0.10))
    }
}
