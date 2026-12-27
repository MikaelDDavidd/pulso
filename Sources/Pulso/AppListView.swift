import PulsoCore
import SwiftUI

struct AppListView: View {
    @Bindable var model: PanelModel
    let apps: [AppGroup]
    let totalCPU: Double
    let system: [SystemProcess]
    @State private var expanded: Set<String> = []

    var body: some View {
        VStack(spacing: 6) {
            Picker("Ordenar por", selection: $model.order) {
                Text("Memória").tag(GroupOrder.memory)
                Text("CPU").tag(GroupOrder.cpu)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .padding([.horizontal, .top], 10)
            if apps.isEmpty {
                ContentUnavailableView("Nenhum processo", systemImage: "square.stack")
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        if model.order == .cpu {
                            SystemRow(
                                share: max(0, totalCPU - apps.reduce(0) { $0 + $1.cpu }),
                                processes: system, isExpanded: expanded.contains("sistema")
                            ) { expanded.formSymmetricDifference(["sistema"]) }
                        }
                        ForEach(apps) { group in
                            GroupRow(model: model, group: group, isExpanded: expanded.contains(group.id)) {
                                expanded.formSymmetricDifference([group.id])
                            }
                            if expanded.contains(group.id) {
                                ForEach(group.processes) { ProcessLine(model: model, row: $0) }
                            }
                        }
                    }
                    .padding(.horizontal, 6)
                }
            }
        }
    }
}

struct GroupRow: View {
    let model: PanelModel
    let group: AppGroup
    let isExpanded: Bool
    let toggle: () -> Void
    @State private var isHovered = false

    var body: some View {
        HStack(spacing: 8) {
            Button(action: toggle) {
                HStack(spacing: 8) {
                    Image(systemName: isExpanded ? "chevron.down" : "chevron.right").font(.caption2).frame(width: 10)
                    Image(nsImage: model.icon(for: group)).resizable().frame(width: 20, height: 20)
                    Text(group.name).lineLimit(1)
                    if group.processes.count > 1 {
                        Text("\(group.processes.count)").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 4)
                    Text(value).monospacedDigit().foregroundStyle(.secondary)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            Button("Encerrar \(group.name)", systemImage: "xmark.circle.fill") { model.quit(group) }
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .opacity(isHovered && !group.isSimulator ? 1 : 0)
                .disabled(group.isSimulator)
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 6)
        .background(isHovered ? AnyShapeStyle(.quaternary) : AnyShapeStyle(.clear), in: .rect(cornerRadius: 6))
        .onHover { isHovered = $0 }
        .contextMenu {
            if !group.isSimulator {
                Button("Encerrar") { model.quit(group) }
                Button("Forçar encerrar", role: .destructive) {
                    model.askForce(title: group.name, targets: group.processes.map(\.identity))
                }
            }
        }
    }

    private var value: String {
        switch model.order {
        case .memory: Int64(group.memory).formatted(.byteCount(style: .memory))
        case .cpu: CPUShare.text(group.cpu)
        }
    }
}

struct ProcessLine: View {
    let model: PanelModel
    let row: ProcessRow

    var body: some View {
        HStack {
            Text(row.name).lineLimit(1).truncationMode(.middle)
            Spacer(minLength: 4)
            Text(CPUShare.text(row.cpu))
            Text(Int64(row.memory).formatted(.byteCount(style: .memory))).frame(width: 70, alignment: .trailing)
        }
        .font(.caption.monospacedDigit())
        .foregroundStyle(.secondary)
        .padding(.leading, 44)
        .padding(.trailing, 30)
        .padding(.vertical, 2)
        .contentShape(.rect)
        .help(row.identity.path)
        .contextMenu {
            Button("Encerrar processo \(row.id)") { model.signal([row.identity], force: false) }
            Button("Forçar encerrar", role: .destructive) { model.askForce(title: row.name, targets: [row.identity]) }
        }
    }
}

/// Abaixo de 10% uma casa decimal, para os pequenos não virarem todos 0%.
enum CPUShare {
    static func text(_ share: Double) -> String {
        share.formatted(.percent.precision(.fractionLength(share < 0.1 ? 1 : 0)))
    }
}
