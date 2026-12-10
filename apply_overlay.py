#!/usr/bin/env python3
import pathlib, shutil, sys
here = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[1]).resolve()
app = root / 'ios-app/HyperCore/App'
path = app / 'RootView.swift'
source = path.read_text()
marker = '@State private var tab: Tab = RootView.initialTab'
anchor = 'content(pad: pad, landscapeConsole: landscapeConsole)\n        }\n    }'
replacement = '''content(pad: pad, landscapeConsole: landscapeConsole)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            if tab == .settings {
                Button { showNXPortIPA = true } label: {
                    Label("NXPort • Central de IPAs", systemImage: "arrow.down.app")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(12)
                }
                .buttonStyle(.bordered)
                .padding(.horizontal, 16)
            }
        }
        .sheet(isPresented: $showNXPortIPA) { NXPortIPAView() }
    }'''
if 'showNXPortIPA' in source:
    if replacement not in source: raise SystemExit('Overlay incompleto: interrompido.')
else:
    if source.count(marker) != 1 or source.count(anchor) != 1:
        raise SystemExit('Estrutura upstream mudou; nenhuma alteração feita.')
    source = source.replace(marker, marker+'\n    @State private var showNXPortIPA = false', 1).replace(anchor, replacement, 1)
    path.write_text(source)
for name in ('NXPortIPAView.swift', 'NXPortURL.swift'):
    shutil.copy2(here/'overlay'/name, app/name)
print('NXPort overlay aplicado.')
