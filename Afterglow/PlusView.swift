import SwiftUI
import StoreKit

struct PlusView: View {
    @Environment(MembershipStore.self) private var membership
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @State private var annual = false
    @State private var showPrivacy = false
    @State private var manageSubscription = false
    private var selectedProduct: Product? {
        membership.products.first { $0.id == (annual ? MembershipStore.yearlyID : MembershipStore.monthlyID) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                PaperBackground()
                ScrollView {
                    VStack(spacing: 22) {
                        HStack(spacing: 7) {
                            SunMark(size: 19)
                            Eyebrow(text: "Afterglow Plus", color: Palette.ink)
                        }.padding(.top, 5)
                        coverFan
                        VStack(spacing: 10) {
                            Text(membership.isPlus ? "Welcome to\nyour creative era." : "A little more\nextraordinary.")
                                .font(.system(size: 39, design: .serif)).tracking(-1.6)
                                .multilineTextAlignment(.center).lineSpacing(-3)
                            Text("For a life that doesn’t fit one style.")
                                .font(.system(size: 13)).foregroundStyle(Palette.muted)
                        }
                        VStack(alignment: .leading, spacing: 15) {
                            benefit("rectangle.stack", "Every signature style", "Editorial, Postcard, and Film. All yours.")
                            benefit("arrow.up.left.and.arrow.down.right", "Beautiful at twice the resolution", "Export 2160 px covers and monthly edition posters.")
                            benefit("heart", "Keep your moments, always", "Your saved covers stay yours if you cancel.")
                        }.padding(.vertical, 3)

                        if membership.isPlus {
                            Label("Your Plus membership is active", systemImage: "checkmark.seal.fill")
                                .font(.system(size: 14, weight: .medium)).foregroundStyle(Palette.ink)
                                .accessibilityIdentifier("plusActive")
                            PrimaryButton(title: "Keep creating", symbol: "arrow.right") { dismiss() }
                            Button("Manage subscription") { manageSubscription = true }.font(.footnote)
                        } else {
                            VStack(spacing: 10) {
                                planRow(isAnnual: false)
                                planRow(isAnnual: true)
                            }
                            PrimaryButton(title: membership.purchasing ? "Connecting to Apple…" : "Get Afterglow Plus", symbol: "arrow.right") {
                                if let selectedProduct { Task { await membership.purchase(selectedProduct) } }
                            }.disabled(selectedProduct == nil || membership.purchasing)
                                .opacity(selectedProduct == nil ? 0.55 : 1)
                                .accessibilityIdentifier("purchasePlus")
                            if membership.products.isEmpty {
                                VStack(spacing: 6) {
                                    Text(membership.loading ? "Loading prices from the App Store…" : "Purchases are currently unavailable.")
                                        .font(.system(size: 11)).foregroundStyle(Palette.muted)
                                    if !membership.loading {
                                        Button("Reload App Store prices") { Task { await membership.loadProducts() } }.font(.system(size: 12))
                                    }
                                }
                            }
                            Text("Payment is charged to your Apple Account at confirmation. Membership renews automatically for the selected period unless canceled at least 24 hours before renewal. Manage or cancel in App Store settings.")
                                .font(.footnote).foregroundStyle(Palette.muted).multilineTextAlignment(.center).lineSpacing(3)
                        }
                        HStack(spacing: 21) {
                            Button("Restore purchases") { Task { await membership.restore() } }.disabled(membership.purchasing)
                            Button("Privacy") { showPrivacy = true }
                            Link("Terms", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                        }.font(.footnote).foregroundStyle(Palette.muted)
                    }.padding(.horizontal, 27).padding(.bottom, 30)
                }.scrollIndicators(.hidden)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: { Image(systemName: "xmark").font(.system(size: 15)).frame(width: 32, height: 32) }
                        .accessibilityLabel("Close Plus")
                }
            }
        }
        .task { if membership.products.isEmpty { await membership.loadProducts() } }
        .onChange(of: scenePhase) { _, value in if value == .active { Task { await membership.refreshEntitlements() } } }
        .manageSubscriptionsSheet(isPresented: $manageSubscription)
        .sheet(isPresented: $showPrivacy) { PrivacyView() }
        .alert("Afterglow Plus", isPresented: Binding(get: { membership.message != nil }, set: { if !$0 { membership.message = nil } })) {
            Button("OK", role: .cancel) { membership.message = nil }
        } message: { Text(membership.message ?? "") }
    }

    private var coverFan: some View {
        ZStack {
            miniCover(.film).rotationEffect(.degrees(-14)).offset(x: -86, y: 14)
            miniCover(.postcard).rotationEffect(.degrees(13)).offset(x: 86, y: 13)
            miniCover(.editorial).rotationEffect(.degrees(-3))
        }.frame(height: 192).padding(.top, 8).padding(.bottom, 8).accessibilityHidden(true)
    }

    private func miniCover(_ style: CoverStyle) -> some View {
        CoverArtwork(cover: LifeCover(title: style.sampleTitle, note: "An ordinary kind of magic.", mood: .golden, style: style, photoName: style.asset, isBundled: true), image: UIImage(named: style.asset))
            .frame(width: 128).shadow(color: .black.opacity(0.19), radius: 13, y: 8)
    }

    private func benefit(_ symbol: String, _ title: String, _ detail: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: symbol).font(.system(size: 20, weight: .light)).frame(width: 28).foregroundStyle(Palette.accent)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(size: 13, weight: .medium))
                Text(detail).font(.system(size: 11)).foregroundStyle(Palette.muted)
            }
        }
    }

    private func planRow(isAnnual: Bool) -> some View {
        let product = membership.products.first { $0.id == (isAnnual ? MembershipStore.yearlyID : MembershipStore.monthlyID) }
        let selected = annual == isAnnual
        return Button {
            selectionHaptic()
            withAnimation(.snappy(duration: 0.2)) { annual = isAnnual }
        } label: {
            HStack(spacing: 13) {
                Image(systemName: selected ? "largecircle.fill.circle" : "circle").font(.system(size: 20))
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(isAnnual ? "Yearly" : "Monthly").font(.system(size: 14, weight: .medium))
                        if isAnnual { Text("BEST VALUE").font(.system(size: 8, weight: .bold)).tracking(0.7).foregroundStyle(Palette.accent) }
                    }
                    Text(isAnnual ? "Billed once a year" : "Billed each month").font(.system(size: 10)).foregroundStyle(Palette.muted)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 3) {
                    Text(product?.displayPrice ?? "—").font(.system(size: 20, design: .serif))
                    Text(product == nil ? "Unavailable" : (isAnnual ? "per year" : "per month"))
                        .font(.system(size: 9)).foregroundStyle(Palette.muted)
                }
            }.padding(17)
                .background(selected ? Palette.olive.opacity(0.7) : .clear, in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(selected ? Palette.ink.opacity(0.7) : Palette.line, lineWidth: selected ? 1.2 : 0.7))
        }.buttonStyle(PressStyle()).accessibilityAddTraits(selected ? .isSelected : [])
            .accessibilityIdentifier(isAnnual ? "yearlyPlan" : "monthlyPlan")
    }
}

struct SettingsView: View {
    @Environment(MembershipStore.self) private var membership
    @Environment(\.dismiss) private var dismiss
    @State private var showPlus = false
    @State private var showPrivacy = false
    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        SunMark(size: 36)
                        Text("Life, well noticed.").font(.system(size: 31, design: .serif))
                        Text("Afterglow turns everyday photos into covers worth keeping. Made for your moments, at your pace.")
                            .font(.system(size: 14)).foregroundStyle(Palette.muted).lineSpacing(4)
                    }.padding(.vertical, 18)
                }.listRowBackground(Color.clear)
                Section("Your membership") {
                    Button { showPlus = true } label: { Label(membership.isPlus ? "Afterglow Plus · Active" : "Discover Afterglow Plus", systemImage: "sun.max") }
                }
                Section("Help") {
                    Link("Contact support", destination: AppLinks.support)
                    Link("Email Afterglow", destination: AppLinks.email)
                }
                Section("The small print") {
                    Button("Privacy & your photos") { showPrivacy = true }
                    Link("Terms of use", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                    Text("Version \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0") · Made with a little attention").font(.footnote).foregroundStyle(Palette.muted)
                }
            }
            .scrollContentBackground(.hidden).background(Palette.paper)
            .navigationTitle("A little about us").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() }.accessibilityIdentifier("closeSettings") } }
        }
        .sheet(isPresented: $showPlus) { PlusView() }
        .sheet(isPresented: $showPrivacy) { PrivacyView() }
    }
}

struct PrivacyView: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text("Your life stays yours.").font(.system(size: 34, design: .serif))
                    Text("Photos and covers\nAfterglow stores the photos you select and the covers you create in this app’s private storage on your device. We do not upload them to a server. Your device’s backups may include this data, depending on your Apple settings.")
                    Text("Photo access\nThe Apple photo picker lets you choose individual images. Afterglow does not request access to your entire photo library. Sharing happens only when you open the share sheet and choose where to send a cover.")
                    Text("Purchases\nApple processes subscriptions. Afterglow reads verified purchase information to unlock Plus. We do not receive your payment card details.")
                    Text("Analytics and advertising\nThis version contains no advertising, analytics SDKs, or cross-app tracking.")
                    Text("Deleting your data\nDelete individual covers from their detail screen. Deleting the app removes its local collection. Export covers you want to keep before deleting the app. Deleting the app does not cancel a subscription; manage it in App Store settings.")
                    Text("Support and privacy questions\nAfterglow is operated by Ethan Acevedo. If you email support, we receive your address, message, and any attachments you choose to send. We use them to answer your request and retain them as needed to resolve it and related follow-up. You can request deletion by emailing us.")
                    Link("akaethanyt@gmail.com", destination: AppLinks.email)
                    Link("Read the full privacy policy", destination: AppLinks.privacy)
                    Text("Updated September 9, 2026").font(.footnote).foregroundStyle(Palette.muted)
                }.font(.system(size: 15)).lineSpacing(5).padding(27)
            }.background(Palette.paper)
                .navigationTitle("Privacy").navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() }.accessibilityIdentifier("closePrivacy") } }
        }
    }
}
