import Clock
import Time

func requireInstant<I: Swift::InstantProtocol>(_ instant: I) {}
requireInstant(Clock.Continuous.Instant.reference)
