#if Point
    import Magnitude
    import Point
    import Segment
    import Testing
    import Vector

    @Suite struct `Segment.Approach Tests` {
        typealias Place = Point::Point<3, Double>
        typealias Arrow = Vector<3, Double>
        typealias Piece = Segment<Place>

        struct Source: RandomNumberGenerator {
            var state: UInt64

            mutating func next() -> UInt64 {
                state &+= 0x9E37_79B9_7F4A_7C15
                var mixed = state
                mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
                mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
                return mixed ^ (mixed >> 31)
            }

            mutating func arrow(within bound: Double) -> Arrow {
                Arrow(InlineArray { _ in Double.random(in: -bound...bound, using: &self) })
            }

            mutating func piece() -> Piece {
                Piece(start: Place(coordinates: arrow(within: 5)), end: Place(coordinates: arrow(within: 5)))
            }
        }

        struct Motion {
            let rows: (Arrow, Arrow, Arrow)
            let shift: Arrow

            init(_ source: inout Source) throws {
                let first = try source.arrow(within: 1).normalized
                let second = try first.cross(source.arrow(within: 1)).normalized
                rows = (first, second, first.cross(second))
                shift = source.arrow(within: 10)
            }

            func turned(_ arrow: Arrow) -> Arrow {
                Arrow(x: rows.0.dot(arrow), y: rows.1.dot(arrow), z: rows.2.dot(arrow))
            }

            func moved(_ place: Place) -> Place {
                Place(coordinates: turned(place.coordinates) + shift)
            }

            func moved(_ piece: Piece) -> Piece {
                Piece(start: moved(piece.start), end: moved(piece.end))
            }
        }

        static let seeds: [UInt64] = Array(1...60)

        static func point(on piece: Piece, at share: Double) -> Arrow {
            piece.start.coordinates.interpolated(to: piece.end.coordinates, at: share)
        }

        static func gap(_ approach: Piece.Approach) -> Double {
            switch approach {
            case .nearest(let here, let there), .parallel(let here, let there):
                (here.coordinates - there.coordinates).length

            case .overlapping: 0
            }
        }

        static func piece(_ from: (Double, Double, Double), _ to: (Double, Double, Double)) -> Piece {
            Piece(start: Place(x: from.0, y: from.1, z: from.2), end: Place(x: to.0, y: to.1, z: to.2))
        }
    }

    extension `Segment.Approach Tests` {
        @Test(arguments: seeds)
        func `No point of a segment is nearer than the nearest one`(seed: UInt64) {
            var source = Source(state: seed)
            let piece = source.piece()
            let place = Place(coordinates: source.arrow(within: 8))
            let least: Double = piece.distance(to: place)
            var best = Double.infinity
            for step in 0...1000 {
                best = min(best, (Self.point(on: piece, at: Double(step) / 1000) - place.coordinates).length)
            }
            #expect(best >= least - 1e-9)
            #expect(best <= least + 0.02)
        }

        @Test(arguments: seeds)
        func `The nearest points of two segments agree with a dense search and move with them`(seed: UInt64) throws {
            var source = Source(state: seed)
            let (first, second) = (source.piece(), source.piece())
            let motion = try Motion(&source)
            let least = Self.gap(first.approach(to: second, within: 1e-9))
            var best = Double.infinity
            for one in 0...200 {
                let here = Self.point(on: first, at: Double(one) / 200)
                for two in 0...200 {
                    best = min(best, (here - Self.point(on: second, at: Double(two) / 200)).length)
                }
            }
            #expect(best >= least - 1e-9)
            #expect(best <= least + 0.1)
            let moved = motion.moved(first).approach(to: motion.moved(second), within: 1e-9)
            #expect(abs(Self.gap(moved) - least) < 1e-8)
        }

        @Test(arguments: seeds)
        func `Parallel segments and overlapping ones are told apart after a motion`(seed: UInt64) throws {
            var source = Source(state: seed)
            let motion = try Motion(&source)
            let base = Self.piece((0, 0, 0), (4, 0, 0))
            let beside = Self.piece((1, 2, 0), (6, 2, 0))
            let over = Self.piece((6, 0, 0), (1, 0, 0))
            guard case .parallel = motion.moved(base).approach(to: motion.moved(beside), within: 1e-9) else {
                Issue.record("Not parallel")
                return
            }
            guard case .overlapping(let shared) = motion.moved(base).approach(to: motion.moved(over), within: 1e-9) else {
                Issue.record("Not overlapping")
                return
            }
            let length = (shared.end.coordinates - shared.start.coordinates).length
            #expect(abs(length - 3) < 1e-8)
        }

        @Test func `Touching, skew and empty segments are each answered`() {
            let base = Self.piece((0, 0, 0), (4, 0, 0))
            let origin = Place(x: 4, y: 0, z: 0)
            #expect(base.approach(to: Self.piece((4, 0, 0), (7, 0, 0)), within: 1e-9) == .nearest(origin, origin))
            #expect(Self.gap(base.approach(to: Self.piece((2, -1, 3), (2, 1, 3)), within: 1e-9)) == 3)
            #expect(Self.gap(base.approach(to: Self.piece((2, 5, 0), (2, 5, 0)), within: 1e-9)) == 5)
            #expect(Self.gap(Self.piece((1, 1, 0), (1, 1, 0)).approach(to: Self.piece((1, 2, 0), (1, 2, 0)), within: 1e-9)) == 1)
            #expect(base.nearest(to: Place(x: -2, y: 1, z: 0)) == base.start)
        }

        @Test func `The point of a segment nearest to its own end is that end, bit for bit`() {
            let piece = Self.piece((0.7, 0, 0), (0.1, 0, 0))
            #expect(piece.start.coordinates + (piece.end.coordinates - piece.start.coordinates) != piece.end.coordinates)
            #expect(piece.nearest(to: piece.end) == piece.end)
        }

        @Test func `A segment as long as the tolerance has no direction`() {
            let base = Self.piece((0, 0, 0), (4, 0, 0))
            let short = Self.piece((1, 2, 0), (2, 2, 0))
            #expect(short.approach(to: base, within: 1) == .nearest(short.start, Place(x: 1, y: 0, z: 0)))
            #expect(short.approach(to: base, within: 0.5) == .parallel(short.start, Place(x: 1, y: 0, z: 0)))
        }

        @Test func `Segments on one line overlap only over more than the tolerance`() {
            let base = Self.piece((0, 0, 0), (4, 0, 0))
            let next = Self.piece((3, 0, 0), (7, 0, 0))
            let between = Place(x: 3, y: 0, z: 0)
            #expect(base.approach(to: next, within: 1) == .nearest(base.end, base.end))
            #expect(base.approach(to: next, within: 0.5) == .overlapping(Piece(start: between, end: base.end)))
        }
    }
#endif
