import SwiftUI

struct ContentView: View {

    @State private var expr = ""
    @State private var shown = ""
    @State private var result = "0"
    @State private var evaluated = false

    private let gap: CGFloat = 10

    var body: some View {
        GeometryReader { geo in
            let column = max(48, (geo.size.width - 24 - gap * 3) / 4)
            VStack(spacing: gap) {
                Spacer(minLength: 0)
                display
                    .padding(.bottom, 10)
                keypad(column: column)
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 8)
        }
        .background(Color.black.ignoresSafeArea())
    }

    private var display: some View {
        VStack(alignment: .trailing, spacing: 4) {
            Text(shown.isEmpty ? " " : shown)
                .font(.system(size: 24, weight: .regular))
                .foregroundColor(Color(white: 0.55))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Text(result)
                .font(.system(size: 64, weight: .light))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.35)
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
    }

    private func keypad(column: CGFloat) -> some View {
        VStack(spacing: gap) {
            HStack(spacing: gap) {
                key("AC", .fn, column)
                key("(", .fn, column)
                key(")", .fn, column)
                key("⌫", .fn, column)
            }
            HStack(spacing: gap) {
                key("7", .num, column)
                key("8", .num, column)
                key("9", .num, column)
                key("÷", .op, column)
            }
            HStack(spacing: gap) {
                key("4", .num, column)
                key("5", .num, column)
                key("6", .num, column)
                key("×", .op, column)
            }
            HStack(spacing: gap) {
                key("1", .num, column)
                key("2", .num, column)
                key("3", .num, column)
                key("−", .op, column)
            }
            HStack(spacing: gap) {
                key("±", .num, column)
                key("0", .num, column)
                key(".", .num, column)
                key("+", .op, column)
            }
            HStack(spacing: gap) {
                key("%", .fn, column)
                key("=", .op, column * 3 + gap * 2, height: column)
            }
        }
    }

    private func key(_ label: String, _ kind: KeyKind, _ width: CGFloat, height: CGFloat? = nil) -> some View {
        Button {
            press(label)
        } label: {
            Text(label)
                .font(.system(size: kind == .op ? 30 : 26, weight: .regular))
                .foregroundColor(kind == .fn ? Color.black : Color.white)
                .frame(width: width, height: height ?? width)
                .background(kind.background)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Input handling

    private func press(_ key: String) {
        switch key {
        case "AC":
            expr = ""
            shown = ""
            result = "0"
            evaluated = false

        case "⌫":
            if evaluated {
                expr = ""
                shown = ""
                result = "0"
                evaluated = false
            } else if !expr.isEmpty {
                expr.removeLast()
                shown = expr
            }

        case "=":
            guard !expr.isEmpty else { return }
            do {
                let value = try Calculator.evaluate(expr)
                let text = Calculator.format(value)
                shown = expr + " ="
                result = text
                expr = text == "错误" ? "" : text
                evaluated = text != "错误"
            } catch {
                shown = expr + " ="
                result = "错误"
                evaluated = false
            }

        case "±":
            expr = toggleSign(expr)
            shown = expr
            evaluated = false

        case "%":
            expr += "%"
            shown = expr
            evaluated = false

        case "÷", "×", "−", "+":
            if evaluated { evaluated = false }
            if !expr.isEmpty, let last = expr.last, "÷×−+".contains(last) {
                expr.removeLast()
            }
            if expr.isEmpty {
                if key == "−" {
                    expr = "−"
                    shown = expr
                }
                return
            }
            expr += key
            shown = expr

        default:
            if evaluated {
                expr = ""
                shown = ""
                evaluated = false
            }
            if key == "." {
                let tail = String(String(expr.reversed().prefix { $0.isNumber || $0 == "." }).reversed())
                if tail.contains(".") { return }
                if expr.isEmpty || "÷×−+(".contains(expr.last!) {
                    expr += "0"
                }
            }
            expr += key
            shown = expr
        }
    }

    private func toggleSign(_ source: String) -> String {
        if let range = source.range(of: "\\(-\\d+\\.?\\d*\\)$", options: .regularExpression) {
            let inner = String(String(source[range]).dropFirst(2).dropLast(1))
            return String(source[source.startIndex..<range.lowerBound]) + inner
        }
        if let range = source.range(of: "\\d+\\.?\\d*$", options: .regularExpression) {
            let number = String(source[range])
            return String(source[source.startIndex..<range.lowerBound]) + "(-" + number + ")"
        }
        return source
    }

    private enum KeyKind {
        case num
        case fn
        case op

        var background: Color {
            switch self {
            case .num: return Color(white: 0.12)
            case .fn: return Color(white: 0.66)
            case .op: return Color(red: 1.0, green: 0.62, blue: 0.04)
            }
        }
    }
}

