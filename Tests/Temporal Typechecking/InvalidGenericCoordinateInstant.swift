import Coordinate
// expected-error: requires that
import Time

func requireInstant<I: Swift::InstantProtocol>(_ instant: I) {}
requireInstant(Coordinate<1, Swift::Duration>(rawValue: .zero))
