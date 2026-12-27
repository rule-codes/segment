#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Magnitude
    import Point
    import Segment
    import Testing

    extension Allocations {
        @Test
        func `Segment.nearest(to:) finds a place between the ends`() {
            let segment = Segment(from: Point(x: 0.0, y: 0.0, z: 0.0), to: Point(x: 4.0, y: 2.0, z: 1.0))
            let place = Point(x: 2.0, y: 3.0, z: 0.0)
            Self.record("Segment.nearest(to:)", expected: 0) { Benchmark.consume(segment.nearest(to: place)) }
        }

        @Test
        func `Segment.distance(to:) measures to a place between the ends`() {
            let segment = Segment(from: Point(x: 0.0, y: 0.0, z: 0.0), to: Point(x: 4.0, y: 2.0, z: 1.0))
            let place = Point(x: 2.0, y: 3.0, z: 0.0)
            Self.record("Segment.distance(to:)", expected: 0) { Benchmark.consume(segment.distance(to: place)) }
        }

        @Test
        func `Segment.approach(to:within:) compares the ends of parallel segments`() {
            let segment = Segment(from: Point(x: 0.0, y: 0.0, z: 0.0), to: Point(x: 4.0, y: 0.0, z: 0.0))
            let other = Segment(from: Point(x: 1.0, y: 2.0, z: 0.0), to: Point(x: 6.0, y: 2.0, z: 0.0))
            Self.record("Segment.approach(to:within:)", expected: 0) {
                Benchmark.consume(segment.approach(to: other, within: .zero))
            }
        }
    }
#endif
