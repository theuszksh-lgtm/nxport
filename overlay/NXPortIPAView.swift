import SwiftUI
import UniformTypeIdentifiers
import Metal
import UIKit

/// Local IPA sharing and official SideStore handoff. No credentials or signing keys are collected.
struct NXPortIPAView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var picking = false
    @State private var remote = ""
    @State private var message: String?
    @State private var files: [URL] = []
    @State private var busy = false
    private let gpu = MTLCreateSystemDefaultDevice()
    private var folder: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("NXPortIPAs", isDirectory: true)
    }
    var body: some View {
        NavigationStack {
            Form {
                Section("Seu aparelho") {
                    LabeledContent("GPU", value: gpu?.name ?? "Não detectada")
                    LabeledContent("RAM física", value: ByteCountFormatter.string(fromByteCount: Int64(ProcessInfo.processInfo.physicalMemory), countStyle: .memory))
                    LabeledContent("Texturas BC", value: gpu?.supportsBCTextureCompression == true ? "Nativas" : "Conversão necessária")
                    LabeledContent("iOS", value: UIDevice.current.systemVersion)
                    Text("A compatibilidade depende do jogo. RAM física não é o limite de memória permitido pelo iOS.").font(.footnote)
                }
                Section("Instalar de um link") {
                    TextField("https://…/app.ipa", text: $remote)
                        .keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                    Button("Abrir no SideStore", systemImage: "arrow.down.app") { installRemote() }
                        .disabled(NXPortURL.install(remote) == nil)
                    Text("O SideStore precisa estar configurado. Ele realiza a assinatura e instalação.").font(.footnote)
                }
                Section("IPAs locais") {
                    Button("Importar IPA", systemImage: "folder.badge.plus") { picking = true }.disabled(busy)
                    if busy { ProgressView("Copiando arquivo…") }
                    if files.isEmpty { Text("Nenhum IPA importado").foregroundStyle(.secondary) }
                    ForEach(files, id: \.self) { file in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(file.lastPathComponent).font(.subheadline).lineLimit(2)
                            HStack {
                                ShareLink(item: file) { Label("Compartilhar", systemImage: "square.and.arrow.up") }
                                Spacer()
                                Button(role: .destructive) { remove(file) } label: { Image(systemName: "trash") }.buttonStyle(.borderless)
                                    .accessibilityLabel("Excluir cópia")
                            }
                        }
                    }
                    Text("Compartilhe com o assinador instalado ou salve em Arquivos. Nenhum IPA é enviado a servidores por este painel.").font(.footnote)
                }
                Section("Sobre") {
                    Text("NXPort experimental · base iBuilderNX 0.2.1. O conversor e o motor permanecem os originais. Use seus próprios jogos e arquivos autorizados.").font(.footnote)
                    Link("Documentação do SideStore", destination: URL(string: "https://docs.sidestore.io/")!)
                }
            }
            .navigationTitle("NXPort • IPAs")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Fechar") { dismiss() }.disabled(busy) } }
            .interactiveDismissDisabled(busy)
            .task { reload() }
            .fileImporter(isPresented: $picking, allowedContentTypes: [UTType(filenameExtension: "ipa") ?? .data]) { result in
                switch result {
                case .success(let url): importIPA(url)
                case .failure(let error): message = error.localizedDescription
                }
            }
            .alert("NXPort", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
                Button("OK", role: .cancel) { message = nil }
            } message: { Text(message ?? "") }
        }
    }
    private func installRemote() {
        guard let url = NXPortURL.install(remote) else { return }
        openURL(url) { accepted in
            if !accepted { message = "SideStore não disponível. Configure-o antes de instalar." }
        }
    }
    private func reload() {
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let dirs = try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil, options: .skipsHiddenFiles)
            files = dirs.flatMap { (try? FileManager.default.contentsOfDirectory(at: $0, includingPropertiesForKeys: nil, options: .skipsHiddenFiles)) ?? [] }
                .filter { $0.pathExtension.lowercased() == "ipa" }.sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
        } catch { message = error.localizedDescription }
    }
    private func importIPA(_ source: URL) {
        guard source.pathExtension.lowercased() == "ipa" else { message = "Escolha um arquivo .ipa."; return }
        let destinationFolder = folder.appendingPathComponent(UUID().uuidString, isDirectory: true)
        busy = true
        Task {
            let failure = await Task.detached(priority: .utility) { () -> String? in
                let access = source.startAccessingSecurityScopedResource()
                defer { if access { source.stopAccessingSecurityScopedResource() } }
                do {
                    let values = try source.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey])
                    guard values.isRegularFile == true, values.isSymbolicLink != true else { return "O arquivo selecionado não é um IPA regular." }
                    try FileManager.default.createDirectory(at: destinationFolder, withIntermediateDirectories: true)
                    try FileManager.default.copyItem(at: source, to: destinationFolder.appendingPathComponent(source.lastPathComponent))
                    var excluded = destinationFolder
                    var metadata = URLResourceValues(); metadata.isExcludedFromBackup = true
                    try? excluded.setResourceValues(metadata)
                    return nil
                } catch {
                    try? FileManager.default.removeItem(at: destinationFolder)
                    return error.localizedDescription
                }
            }.value
            busy = false
            if let failure { message = failure }
            reload()
        }
    }
    private func remove(_ file: URL) {
        do { try FileManager.default.removeItem(at: file.deletingLastPathComponent()); reload() }
        catch { message = error.localizedDescription }
    }
}
