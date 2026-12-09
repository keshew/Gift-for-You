import SwiftUI

struct GiftNotesView: View {
    var body: some View {
        DetailScroll(title: "Gift Notes") {
            GlassCard {
                VStack(alignment: .leading, spacing: 10) {
                    Label("A good idea, kept well", systemImage: "envelope.open")
                        .font(.title2.weight(.bold)).foregroundStyle(GCColor.text)
                    Text("Walkthroughs for your people, plans and memories. Every guide is available offline.")
                        .font(.subheadline).foregroundStyle(GCColor.text.opacity(0.65))
                }.frame(maxWidth: .infinity, alignment: .leading)
            }
            ForEach(GiftNote.builtIn) { topic in
                NavigationLink {
                    GiftNoteDetailView(topic: topic)
                } label: {
                    SimpleItemCard(title: topic.title, subtitle: topic.summary, symbol: topic.symbol, tint: GCColor.accent)
                }.buttonStyle(.plain)
            }
        }
    }
}

private struct GiftNoteDetailView: View {
    let topic: GiftNote

    var body: some View {
        DetailScroll(title: topic.title) {
            GlassCard {
                VStack(alignment: .leading, spacing: 20) {
                    Label(topic.title, systemImage: topic.symbol)
                        .font(.title2.weight(.bold))
                    Text(topic.summary)
                        .font(.headline)
                    ForEach(Array(topic.steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .top, spacing: 12) {
                            Text("\(index + 1).")
                                .fontWeight(.bold)
                                .foregroundStyle(GCColor.accent)
                            Text(step)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
                .foregroundStyle(GCColor.text)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}
