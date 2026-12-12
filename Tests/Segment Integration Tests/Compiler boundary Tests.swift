#if Affine
    #if os(macOS)
        import Compiler_Test_Support
        import Foundation
        import Testing

        private final class CompilerBoundaryBundle: NSObject {}

        @Test
        func `Importing temporal composition does not grant instant protocol conformances`() throws {
            let fixtures = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
                .deletingLastPathComponent()
                .appendingPathComponent("Temporal Typechecking")
            let products = try Compiler.Products(holding: "Segment", above: Bundle(for: CompilerBoundaryBundle.self))
            let scratch = FileManager.default.temporaryDirectory
                .appendingPathComponent("compiler-boundary-\(UUID().uuidString)")
            try FileManager.default.createDirectory(at: scratch, withIntermediateDirectories: true)
            defer { try? FileManager.default.removeItem(at: scratch) }
            let arguments =
                [
                    "-typecheck", "-swift-version", "6",
                    "-enable-upcoming-feature", "MemberImportVisibility",
                    "-enable-upcoming-feature", "InternalImportsByDefault",
                    "-enable-experimental-feature", "Lifetimes",
                    "-module-cache-path", scratch.appendingPathComponent("modules").path,
                ] + products.search
            let files = try FileManager.default.contentsOfDirectory(at: fixtures, includingPropertiesForKeys: nil)
                .filter { $0.pathExtension == "swift" }
                .sorted { $0.lastPathComponent < $1.lastPathComponent }
            let valid = files.filter { $0.lastPathComponent.hasPrefix("Valid") }
            let invalid = files.filter { $0.lastPathComponent.hasPrefix("Invalid") }
            try #require(!valid.isEmpty && !invalid.isEmpty, "No compiler fixtures in \(fixtures.path)")

            for fixture in valid {
                let run = try Compiler.run(arguments + [fixture.path])
                #expect(run.succeeded, "Valid client \(fixture.lastPathComponent) failed:\n\(run.output)")
            }
            let diagnostics = [
                "InvalidClockCoordinateInstant.swift": "requires that",
                "InvalidGenericCoordinateInstant.swift": "requires that",
                "InvalidMixedDomainAffine.swift": "cannot convert value of type",
                "InvalidTemporalCoordinateInstant.swift": "requires that",
                "InvalidTimeInstantProtocol.swift": "requires that",
            ]
            #expect(Set(invalid.map(\.lastPathComponent)) == Set(diagnostics.keys))
            for fixture in invalid {
                let expected = try #require(
                    diagnostics[fixture.lastPathComponent],
                    "Missing diagnostic expectation: \(fixture.lastPathComponent)"
                )
                let run = try Compiler.run(arguments + [fixture.path])
                #expect(run.rejected, "\(fixture.lastPathComponent) unexpectedly typechecked")
                #expect(run.resolved, "\(fixture.lastPathComponent):\n\(run.output)")
                #expect(run.output.contains(expected), "\(fixture.lastPathComponent):\n\(run.output)")
            }
        }
    #endif
#endif
