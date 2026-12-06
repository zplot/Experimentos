import AlgebraPackage
import Vapor

/// Experiment 1: addition and multiplication in the ring Z/nZ.
struct Exp1Controller: RouteCollection {
    /// Upper bound for n so that a * b (with a, b < n) never overflows Int.
    static let maxN = 1_000_000_000

    func boot(routes: any RoutesBuilder) throws {
        let exp1 = routes.grouped("exp1")
        exp1.get(use: show)
        exp1.post(use: calculate)
    }

    /// GET /exp1 — shows the empty form.
    @Sendable
    func show(req: Request) async throws -> View {
        try await req.view.render("exp1", Exp1Context())
    }

    /// POST /exp1 — reads the form, computes a + b and a * b in Zn and shows the result.
    @Sendable
    func calculate(req: Request) async throws -> View {
        // Fields are decoded as optional strings so that empty or invalid
        // input produces a friendly message instead of a 400 error.
        let form = try req.content.decode(Exp1Form.self)
        var context = Exp1Context(n: form.n ?? "", a: form.a ?? "", b: form.b ?? "")

        guard let n = Int(context.n.trimmingCharacters(in: .whitespaces)),
              let a = Int(context.a.trimmingCharacters(in: .whitespaces)),
              let b = Int(context.b.trimmingCharacters(in: .whitespaces))
        else {
            context.error = "n, a y b deben ser números enteros."
            return try await req.view.render("exp1", context)
        }

        // Zn(n) has a precondition n > 0: validate first so the server never crashes.
        guard (1...Self.maxN).contains(n) else {
            context.error = "n debe estar entre 1 y \(Self.maxN)."
            return try await req.view.render("exp1", context)
        }

        let ring = Zn(n)
        let x = ring.create(a)
        let y = ring.create(b)

        context.result = Exp1Result(
            ring: ring.name,
            n: n,
            a: x.value,
            b: y.value,
            sum: ring.add(x, y).value,
            product: ring.multiply(x, y).value
        )
        return try await req.view.render("exp1", context)
    }
}

/// Data sent by the HTML form.
struct Exp1Form: Content {
    var n: String?
    var a: String?
    var b: String?
}

/// Data passed to the `exp1.leaf` template.
struct Exp1Context: Encodable {
    var n = ""
    var a = ""
    var b = ""
    var error: String?
    var result: Exp1Result?
}

/// Result of the operations, with a and b already reduced modulo n.
struct Exp1Result: Encodable {
    let ring: String
    let n: Int
    let a: Int
    let b: Int
    let sum: Int
    let product: Int
}
