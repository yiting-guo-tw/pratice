import SwiftUI

struct QuestionVisualView: View {
    let visual: VisualHint
    let compact: Bool

    var body: some View {
        switch visual.kind {
        case .intonation:
            IntonationVisualView(
                refNote: visual.title,
                refHz: visual.refHz,
                centsHint: visual.centsHint,
                subtitle: visual.subtitle.isEmpty ? "測試音誤差" : visual.subtitle,
                compact: compact
            )
        case .staffNote:
            MusicStaffView(
                clef: visual.staffClef,
                mode: .note(step: visual.staffStep, accidental: visual.staffAccidental),
                compact: compact
            )
        case .keySignature:
            MusicStaffView(
                clef: .treble,
                mode: .keySignature(count: visual.keySigCount, isSharp: visual.keySigIsSharp),
                compact: compact
            )
        case .keyboard:
            PianoKeyboardView(highlightedMidis: visual.highlightedMidis)
                .frame(height: compact ? 52 : 74)
        case .label:
            HStack(spacing: 10) {
                Image(systemName: "waveform.circle.fill")
                    .font(compact ? .title3 : .title2)
                    .foregroundStyle(.indigo)
                VStack(alignment: .leading, spacing: 2) {
                    Text(visual.title)
                        .font(compact ? .subheadline.bold() : .headline)
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    if !visual.subtitle.isEmpty {
                        Text(visual.subtitle)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, compact ? 6 : 10)
            .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
        case .none:
            EmptyView()
        }
    }
}

struct IntonationVisualView: View {
    let refNote: String
    let refHz: Double
    let centsHint: Int
    var subtitle: String = "測試音誤差"
    let compact: Bool

    var body: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text("基準音")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(refNote)
                        .font(compact ? .subheadline.bold() : .title3.bold())
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    Text(String(format: "%.1f Hz", refHz))
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 4)
            Image(systemName: "arrow.right")
                .font(.caption.bold())
                .foregroundStyle(.indigo)
            Spacer(minLength: 4)
            VStack(alignment: .trailing, spacing: 2) {
                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text("±\(centsHint) cents")
                    .font(compact ? .caption.bold() : .subheadline.bold())
                    .foregroundStyle(.indigo)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, compact ? 6 : 10)
        .background(Color.indigo.opacity(0.09), in: RoundedRectangle(cornerRadius: 10))
    }
}

enum StaffDisplayMode {
    case note(step: Int, accidental: Int)
    case keySignature(count: Int, isSharp: Bool)
}

struct MusicStaffView: View {
    let clef: StaffClef
    let mode: StaffDisplayMode
    let compact: Bool

    // Unified relative steps: 0 = bottom line, 2 = 2nd, 4 = middle, 6 = 4th, 8 = top line
    private let staffLineSteps = [0, 2, 4, 6, 8]
    // Sharp order on treble staff (relative to bottom line E4=0): F5(8), C5(5), G5(9), D5(6)
    private let sharpSteps = [8, 5, 9, 6]
    // Flat order on treble staff (relative to bottom line E4=0): B4(4), E5(7), A4(3), D5(6)
    private let flatSteps = [4, 7, 3, 6]

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let lineSpacing = min(h / 7.5, compact ? 7.5 : 10.0)
            let halfStep = lineSpacing / 2.0
            let centerY = h * 0.54
            // Step 4 is the middle line
            let yForStep: (Int) -> CGFloat = { step in
                centerY - CGFloat(step - 4) * halfStep
            }

            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.primary.opacity(0.05))

                // 5 horizontal staff lines
                Path { path in
                    for s in staffLineSteps {
                        let y = yForStep(s)
                        path.move(to: CGPoint(x: 12, y: y))
                        path.addLine(to: CGPoint(x: w - 12, y: y))
                    }
                }
                .stroke(Color.primary.opacity(0.45), lineWidth: 1)

                // Clef glyph
                if clef == .treble {
                    Text("𝄞")
                        .font(.system(size: lineSpacing * 4.4))
                        .foregroundStyle(.primary.opacity(0.85))
                        .position(x: 28, y: yForStep(3))
                } else {
                    Text("𝄢")
                        .font(.system(size: lineSpacing * 3.4))
                        .foregroundStyle(.primary.opacity(0.85))
                        .position(x: 30, y: yForStep(5))
                }

                switch mode {
                case .note(let step, let accidental):
                    let noteX = w * 0.56
                    let noteY = yForStep(step)

                    // Ledger line below (-2) or above (10)
                    if step <= -2 {
                        Path { p in
                            let ly = yForStep(-2)
                            p.move(to: CGPoint(x: noteX - lineSpacing * 1.1, y: ly))
                            p.addLine(to: CGPoint(x: noteX + lineSpacing * 1.1, y: ly))
                        }
                        .stroke(Color.primary.opacity(0.75), lineWidth: 1.2)
                    } else if step >= 10 {
                        Path { p in
                            let ly = yForStep(10)
                            p.move(to: CGPoint(x: noteX - lineSpacing * 1.1, y: ly))
                            p.addLine(to: CGPoint(x: noteX + lineSpacing * 1.1, y: ly))
                        }
                        .stroke(Color.primary.opacity(0.75), lineWidth: 1.2)
                    }

                    // Accidental symbol
                    if accidental != 0 {
                        Text(accidental > 0 ? "♯" : "♭")
                            .font(.system(size: lineSpacing * 1.9, weight: .semibold))
                            .foregroundStyle(.indigo)
                            .position(x: noteX - lineSpacing * 1.4, y: noteY)
                    }

                    // Stem
                    Path { p in
                        if step < 4 {
                            let sx = noteX + lineSpacing * 0.52
                            p.move(to: CGPoint(x: sx, y: noteY))
                            p.addLine(to: CGPoint(x: sx, y: noteY - lineSpacing * 2.8))
                        } else {
                            let sx = noteX - lineSpacing * 0.52
                            p.move(to: CGPoint(x: sx, y: noteY))
                            p.addLine(to: CGPoint(x: sx, y: noteY + lineSpacing * 2.8))
                        }
                    }
                    .stroke(Color.indigo, lineWidth: 1.5)

                    // Notehead
                    Ellipse()
                        .fill(Color.indigo)
                        .frame(width: lineSpacing * 1.25, height: lineSpacing * 0.92)
                        .rotationEffect(.degrees(-20))
                        .position(x: noteX, y: noteY)

                case .keySignature(let count, let isSharp):
                    if count == 0 {
                        Text("無升降記號")
                            .font(.caption.bold())
                            .foregroundStyle(.indigo)
                            .position(x: w * 0.60, y: centerY)
                    } else {
                        let steps = isSharp ? sharpSteps : flatSteps
                        let symbol = isSharp ? "♯" : "♭"
                        ForEach(0..<min(count, steps.count), id: \.self) { idx in
                            let x = 58 + CGFloat(idx) * (lineSpacing * 1.55)
                            let y = yForStep(steps[idx])
                            Text(symbol)
                                .font(.system(size: lineSpacing * 2.1, weight: .bold))
                                .foregroundStyle(.indigo)
                                .position(x: x, y: y)
                        }
                    }
                }
            }
        }
        .frame(height: compact ? 54 : 78)
    }
}

struct PianoKeyboardView: View {
    let highlightedMidis: [Int]

    // 10 white keys: C4(60) D4(62) E4(64) F4(65) G4(67) A4(69) B4(71) C5(72) D5(74) E5(76)
    private let whiteMidis = [60, 62, 64, 65, 67, 69, 71, 72, 74, 76]
    private let blackKeys: [(midi: Int, offset: CGFloat)] = [
        (61, 0.68),
        (63, 1.68),
        (66, 3.68),
        (68, 4.68),
        (70, 5.68),
        (73, 7.68),
        (75, 8.68)
    ]

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let whiteW = w / CGFloat(whiteMidis.count)
            let blackW = whiteW * 0.64
            let blackH = h * 0.60
            let highlightSet = Set(highlightedMidis)

            ZStack(alignment: .topLeading) {
                HStack(spacing: 1) {
                    ForEach(whiteMidis, id: \.self) { midi in
                        let active = highlightSet.contains(midi)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(active ? Color.indigo : Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 4)
                                    .stroke(Color.black.opacity(0.25), lineWidth: 0.8)
                            )
                    }
                }

                ForEach(blackKeys, id: \.midi) { key in
                    let active = highlightSet.contains(key.midi)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(active ? Color.indigo : Color.black.opacity(0.88))
                        .overlay(
                            RoundedRectangle(cornerRadius: 3)
                                .stroke(active ? Color.white.opacity(0.7) : Color.clear, lineWidth: 0.8)
                        )
                        .frame(width: blackW, height: blackH)
                        .offset(x: key.offset * whiteW, y: 0)
                }
            }
        }
    }
}
