import Affine
import Clock
import Coordinate
import Tagged
import Time

struct Fixture: ~Copyable {}
let instant: Time.Coordinate = Time.Coordinate.reference
let coordinate: Time.Coordinate = instant
let representation: Tagged<Time, Coordinate::Coordinate<1, Swift::Duration>> = instant
let clock: Clock.Instant<Fixture> = Tagged<Fixture, Time.Coordinate>(_unchecked: instant)
let relation = Time.Coordinate.temporal.tagged(Fixture.self)
let later: Clock.Instant<Fixture> = try relation.translated(clock, by: .seconds(1))
let deadline = Clock.Deadline.at(later)
let duration: Swift::Duration = try relation.displacement(from: clock, to: later)
