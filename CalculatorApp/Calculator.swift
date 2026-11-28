import Foundation

enum CalcError: Error {
    case invalid
    case divisionByZero
}

enum Token {
    case number(Double)
    case op(Character)
}

/// Recursive-descent evaluator. No NSExpression, no eval — only + - * / % and parentheses.
struct Calculator {

    static func evaluate(_ source: String) throws -> Double {
        let tokens = try tokenize(source)
        guard !tokens.isEmpty else { throw CalcError.invalid }
        var parser = Parser(tokens: tokens)
        let value = try parser.parseExpression()
        guard parser.isAtEnd else { throw CalcError.invalid }
        return value
    }

    static func tokenize(_ source: String) throws -> [Token] {
        let chars = Array(source)
        var tokens: [Token] = []
        var i = 0
        while i < chars.count {
            let c = chars[i]
            if c == " " {
                i += 1
                continue
            }
            if c.isNumber || c == "." {
                var text = ""
                var j = i
                while j < chars.count, chars[j].isNumber || chars[j] == "." {
                    text.append(chars[j])
                    j += 1
                }
                guard let value = Double(text) else { throw CalcError.invalid }
                tokens.append(.number(value))
                i = j
                continue
            }
            switch c {
            case "×", "*":
                tokens.append(.op("*"))
            case "÷", "/":
                tokens.append(.op("/"))
            case "−", "-":
                tokens.append(.op("-"))
            case "+", "%", "(", ")":
                tokens.append(.op(c))
            default:
                throw CalcError.invalid
            }
            i += 1
        }
        return tokens
    }

    static func format(_ value: Double) -> String {
        if value.isNaN || value.isInfinite { return "错误" }
        if value == 0 { return "0" }
        let magnitude = abs(value)
        if magnitude >= 1e15 || magnitude < 1e-9 {
            return String(format: "%.6e", value)
        }
        var text = String(format: "%.12g", value)
        if text == "-0" { text = "0" }
        return text
    }
}

private struct Parser {
    let tokens: [Token]
    var index = 0

    var isAtEnd: Bool { index >= tokens.count }

    private func peek() -> Token? {
        index < tokens.count ? tokens[index] : nil
    }

    private mutating func advance() -> Token {
        let token = tokens[index]
        index += 1
        return token
    }

    mutating func parseExpression() throws -> Double {
        var value = try parseTerm()
        while let token = peek(), case .op(let op) = token, op == "+" || op == "-" {
            _ = advance()
            let rhs = try parseTerm()
            value = op == "+" ? value + rhs : value - rhs
        }
        return value
    }

    mutating func parseTerm() throws -> Double {
        var value = try parsePostfix()
        while let token = peek(), case .op(let op) = token, op == "*" || op == "/" {
            _ = advance()
            let rhs = try parsePostfix()
            if op == "/" {
                if rhs == 0 { throw CalcError.divisionByZero }
                value /= rhs
            } else {
                value *= rhs
            }
        }
        return value
    }

    mutating func parsePostfix() throws -> Double {
        var value = try parsePrimary()
        while let token = peek(), case .op(let op) = token, op == "%" {
            _ = advance()
            value /= 100
        }
        return value
    }

    mutating func parsePrimary() throws -> Double {
        guard let token = peek() else { throw CalcError.invalid }
        switch token {
        case .number(let value):
            _ = advance()
            return value
        case .op(let op):
            if op == "(" {
                _ = advance()
                let value = try parseExpression()
                guard let next = peek(), case .op(let close) = next, close == ")" else {
                    throw CalcError.invalid
                }
                _ = advance()
                return value
            }
            if op == "-" {
                _ = advance()
                let value = try parsePrimary()
                return -value
            }
            if op == "+" {
                _ = advance()
                return try parsePrimary()
            }
            throw CalcError.invalid
        }
    }
}
