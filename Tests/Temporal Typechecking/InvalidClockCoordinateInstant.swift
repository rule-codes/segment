import Clock
// expected-error: requires that
import Time

func requireInstant<I: Swift::InstantProtocol>(_ instant: I) {}
requireInstant(Clock.Continuous.Instant.reference)
