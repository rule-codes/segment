import Affine
import Clock
import Time

let relation = Time.Coordinate.temporal.tagged(Clock.Continuous.self)
let invalid = try relation.translated(Clock.Suspending.Instant.reference, by: .seconds(1))
