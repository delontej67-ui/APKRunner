import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var library: APKLibrary
    @State private var showingImporter = false
    @State private var selectedTab = 0
    @State private var notice: String?

    var body: some View {
        ZStack {
            Color(red: 0.035, green: 0.04, blue: 0.055).ignoresSafeArea()
            VStack(spacing: 0) {
                header
                if selectedTab == 0 { libraryScreen } else { runtimeScreen }
                bottomBar
            }
        }
        .fileImporter(isPresented: $showingImporter, allowedContentTypes: [UTType(filenameExtension: "apk") ?? .data], allowsMultipleSelection: true) { result in
            do { for url in try result.get() { try library.importAPK(from: url) } }
            catch { notice = error.localizedDescription }
        }
        .alert("APKRunner", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) {
            Button("OK", role: .cancel) { notice = nil }
        } message: { Text(notice ?? "") }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("APK").font(.system(size: 29, weight: .black, design: .rounded))
                Text("RUNNER").font(.system(size: 11, weight: .bold, design: .rounded)).tracking(4).foregroundStyle(.white.opacity(0.48))
            }
            Spacer()
            Image(systemName: "shippingbox.fill").font(.system(size: 18, weight: .semibold))
                .frame(width: 46, height: 46).background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 15))
        }.foregroundStyle(.white).padding(.horizontal, 22).padding(.top, 18).padding(.bottom, 24)
    }

    private var libraryScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 9) {
                    Text("YOUR ANDROID LIBRARY").font(.caption.weight(.bold)).tracking(1.5).foregroundStyle(.white.opacity(0.48))
                    Text("Your apps.\nOne place.").font(.system(size: 34, weight: .bold, design: .rounded)).foregroundStyle(.white)
                    Text("Import APK files and keep them organized.").font(.subheadline).foregroundStyle(.white.opacity(0.55))
                    Button { showingImporter = true } label: {
                        Label("Import APK", systemImage: "plus").font(.headline).foregroundStyle(.black)
                            .frame(maxWidth: .infinity).padding(.vertical, 16)
                            .background(.white, in: RoundedRectangle(cornerRadius: 16))
                    }.padding(.top, 8)
                }
                HStack {
                    Text("IMPORTED FILES").font(.caption.weight(.bold)).tracking(1.4).foregroundStyle(.white.opacity(0.5))
                    Spacer()
                    Text("\(library.items.count) FILES").font(.caption2.weight(.bold)).foregroundStyle(.white.opacity(0.4))
                }.padding(.top, 8)
                if library.items.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "square.stack.3d.up").font(.system(size: 30)).foregroundStyle(.white.opacity(0.45))
                        Text("No APKs yet").font(.headline).foregroundStyle(.white)
                        Text("Tap Import APK to choose a file.").font(.subheadline).foregroundStyle(.white.opacity(0.45))
                    }.frame(maxWidth: .infinity).padding(.vertical, 42)
                        .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 20))
                } else {
                    ForEach(library.items) { item in
                        HStack(spacing: 13) {
                            Image(systemName: "shippingbox").font(.system(size: 23, weight: .medium))
                                .foregroundStyle(.white).frame(width: 48, height: 48)
                                .background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 14))
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.name).font(.subheadline.weight(.semibold)).foregroundStyle(.white).lineLimit(1)
                                Text(item.fileName).font(.caption).foregroundStyle(.white.opacity(0.42)).lineLimit(1)
                            }
                            Spacer()
                            Menu {
                                Button(role: .destructive) { library.remove(item) } label: { Label("Remove", systemImage: "trash") }
                            } label: { Image(systemName: "ellipsis").foregroundStyle(.white.opacity(0.7)).padding(8) }
                        }.padding(13).background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 17))
                    }
                }
                Text("iOS cannot run APK files directly. Launching them requires a separately hosted Android runtime; imported files are stored locally for now.")
                    .font(.caption).foregroundStyle(.white.opacity(0.42)).padding(.top, 4)
            }.padding(.horizontal, 22).padding(.bottom, 25)
        }
    }

    private var runtimeScreen: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("ANDROID RUNTIME").font(.caption.weight(.bold)).tracking(1.5).foregroundStyle(.white.opacity(0.5))
            Text("Run apps remotely.").font(.system(size: 32, weight: .bold, design: .rounded)).foregroundStyle(.white)
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: "cloud.slash").font(.system(size: 28)).foregroundStyle(.white)
                Text("Runtime not connected").font(.headline).foregroundStyle(.white)
                Text("A secure Android emulator service must be configured before APKs can be launched. This starter app does not emulate Android on the iPhone.")
                    .font(.subheadline).foregroundStyle(.white.opacity(0.55))
            }.padding(20).frame(maxWidth: .infinity, alignment: .leading)
                .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
            Spacer()
        }.padding(22)
    }

    private var bottomBar: some View {
        HStack(spacing: 0) {
            tab("square.grid.2x2.fill", title: "Library", index: 0)
            tab("display", title: "Runtime", index: 1)
        }.padding(.top, 12).padding(.bottom, 8).background(Color.black.opacity(0.35))
    }

    private func tab(_ icon: String, title: String, index: Int) -> some View {
        Button { selectedTab = index } label: {
            VStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 17, weight: .semibold))
                Text(title).font(.caption2.weight(.semibold))
            }.foregroundStyle(selectedTab == index ? .white : .white.opacity(0.38)).frame(maxWidth: .infinity)
        }
    }
}
