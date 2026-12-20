#if (os(macOS) || os(Linux)) && !DEBUG
    import Affine
    import Benchmark
    import Segment
    import Testing

    extension Allocations {
        @Test
        func `Segment.displacement(using:) reads the displacement of its ends`() {
            let affine = Affine<Int, Int, CancellationError>(
                translating: { point, offset in point + offset },
                displacement: { start, end in end - start }
            )
            Self.record("Segment.displacement(using:)", expected: 0) {
                Benchmark.consume((try? Segment(from: 1, to: 4).displacement(using: affine)) ?? 0)
            }
        }

        @Test
        func `Segment.translated(by:using:) moves both ends`() {
            let affine = Affine<Int, Int, CancellationError>(
                translating: { point, offset in point + offset },
                displacement: { start, end in end - start }
            )
            Self.record("Segment.translated(by:using:)", expected: 0) {
                Benchmark.consume(
                    (try? Segment(from: 1, to: 4).translated(by: 2, using: affine)) ?? Segment(from: 0, to: 0)
                )
            }
        }
    }
#endif
