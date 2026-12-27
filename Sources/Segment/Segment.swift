public struct Segment<Point> {
    public var start: Point
    public var end: Point

    @inlinable
    public init(start: Point, end: Point) {
        self.start = start
        self.end = end
    }
}

extension Segment {

    @inlinable
    public var reversed: Self { Self(start: end, end: start) }

    @inlinable
    public func map<Result, Failure: Swift::Error>(
        _ transform: (Point) throws(Failure) -> Result
    ) throws(Failure) -> Segment<Result> {
        try Segment<Result>(start: transform(start), end: transform(end))
    }
}

extension Segment: Equatable where Point: Equatable {}
extension Segment: Hashable where Point: Hashable {}
extension Segment: Sendable where Point: Sendable {}

#if !hasFeature(Embedded)
    extension Segment: Encodable where Point: Encodable {}
    extension Segment: Decodable where Point: Decodable {}
#endif

extension Segment {
    @inlinable
    public init(from start: Point, to end: Point) {
        self.init(start: start, end: end)
    }
}

#if Affine
    public import Affine

    extension Segment {

        @inlinable
        public func displacement<Displacement, Failure: Swift::Error>(
            using affine: Affine<Point, Displacement, Failure>
        ) throws(Failure) -> Displacement {
            try affine.displacement(from: start, to: end)
        }

        @inlinable
        public func translated<Displacement, Failure: Swift::Error>(
            by displacement: Displacement,
            using affine: Affine<Point, Displacement, Failure>
        ) throws(Failure) -> Self {
            try map { point throws(Failure) in
                try affine.translated(point, by: displacement)
            }
        }
    }
#endif

#if Point
    public import Line
    public import Magnitude
    public import Point
    public import Vector

    extension Segment {
        @inlinable
        public func nearest<let N: Int, Scalar: FloatingPoint>(to other: Point) -> Point
        where Point == Point::Point<N, Scalar> {
            let along = Self.vector(from: start, to: end)
            let square = offset(of: end, along: along)
            guard square > .zero else { return start }
            let share = offset(of: other, along: along) / square
            guard share > .zero else { return start }
            guard share < 1 else { return end }
            return moved(along, by: share)
        }

        @inlinable
        public func distance<let N: Int, Scalar: FloatingPoint>(to other: Point) -> Scalar
        where Point == Point::Point<N, Scalar> {
            Self.vector(from: nearest(to: other), to: other).length
        }

        @inlinable
        public func approach<let N: Int, Scalar: FloatingPoint & Magnitude.Scalar>(
            to other: Self,
            within tolerance: Magnitude<Scalar>
        ) -> Approach where Point == Point::Point<N, Scalar> {
            guard let first = line(longerThan: tolerance), let second = other.line(longerThan: tolerance) else {
                let pair = closest(to: other)
                return .nearest(pair.0, pair.1)
            }
            switch first.approach(to: second, within: tolerance) {
            case .nearest(let here, let there):
                if distance(to: here) <= tolerance.value, other.distance(to: there) <= tolerance.value {
                    return .nearest(here, there)
                }
                let pair = closest(to: other)
                return .nearest(pair.0, pair.1)

            case .parallel:
                let pair = closest(to: other)
                return .parallel(pair.0, pair.1)

            case .coinciding:
                if let shared = stretch(with: other, longerThan: tolerance) { return .overlapping(shared) }
                let pair = closest(to: other)
                return .nearest(pair.0, pair.1)
            }
        }

        @inlinable
        func line<let N: Int, Scalar: FloatingPoint & Magnitude.Scalar>(
            longerThan tolerance: Magnitude<Scalar>
        ) -> Line<Point, Vector<N, Scalar>>? where Point == Point::Point<N, Scalar> {
            let along = Self.vector(from: start, to: end)
            do throws(Line<Point, Vector<N, Scalar>>.Error) {
                let line = try Line(point: start, direction: along)
                return along.length > tolerance.value ? line : nil
            } catch {
                return nil
            }
        }

        @inlinable
        func closest<let N: Int, Scalar: FloatingPoint>(to other: Self) -> (Point, Point)
        where Point == Point::Point<N, Scalar> {
            var best = (start, other.nearest(to: start))
            var least: Scalar = Self.vector(from: best.1, to: best.0).length
            for pair in [(end, other.nearest(to: end)), (nearest(to: other.start), other.start), (nearest(to: other.end), other.end)] {
                let distance = Self.vector(from: pair.1, to: pair.0).length
                if distance < least { (best, least) = (pair, distance) }
            }
            return best
        }

        @inlinable
        func stretch<let N: Int, Scalar: FloatingPoint & Magnitude.Scalar>(
            with other: Self,
            longerThan tolerance: Magnitude<Scalar>
        ) -> Self? where Point == Point::Point<N, Scalar> {
            let along = Self.vector(from: start, to: end)
            let square = offset(of: end, along: along)
            let one = offset(of: other.start, along: along) / square
            let two = offset(of: other.end, along: along) / square
            let low = Swift.max(.zero, Swift.min(one, two))
            let high = Swift.min(1, Swift.max(one, two))
            guard (high - low) * along.length > tolerance.value else { return nil }
            return Self(start: moved(along, by: low), end: moved(along, by: high))
        }

        @inlinable
        static func vector<let N: Int, Scalar: FloatingPoint>(from start: Point, to end: Point) -> Vector<N, Scalar>
        where Point == Point::Point<N, Scalar> {
            end.coordinates - start.coordinates
        }

        @inlinable
        func offset<let N: Int, Scalar: FloatingPoint>(of point: Point, along direction: Vector<N, Scalar>) -> Scalar
        where Point == Point::Point<N, Scalar> {
            Self.vector(from: start, to: point).dot(direction)
        }

        @inlinable
        func moved<let N: Int, Scalar: FloatingPoint>(_ direction: Vector<N, Scalar>, by share: Scalar) -> Point
        where Point == Point::Point<N, Scalar> {
            Point::Point(coordinates: start.coordinates + direction.scaled(by: share))
        }
    }
#endif
