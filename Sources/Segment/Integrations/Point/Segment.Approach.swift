#if Point
    extension Segment {
        @frozen public enum Approach {
            case nearest(Point, Point)
            case parallel(Point, Point)
            case overlapping(Segment<Point>)
        }
    }

    extension Segment.Approach: Equatable where Point: Equatable {}
    extension Segment.Approach: Hashable where Point: Hashable {}
    extension Segment.Approach: Sendable where Point: Sendable {}
#endif
