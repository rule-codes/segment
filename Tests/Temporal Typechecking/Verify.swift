import Foundation

private struct VerificationFailure: Swift.Error, CustomStringConvertible {
    let description: String
}

private func verify() throws(VerificationFailure) {
    guard CommandLine.arguments.count == 2 else {
        throw VerificationFailure(description: "Pass the atoms workspace Build/Products/Debug directory")
    }
    let products = URL(fileURLWithPath: CommandLine.arguments[1]).path
    let fixtures = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    let scratch = FileManager.default.temporaryDirectory
        .appendingPathComponent("temporal-ownership-typecheck-\(UUID().uuidString)")
    do {
        try FileManager.default.createDirectory(at: scratch, withIntermediateDirectories: true)
    } catch {
        throw VerificationFailure(description: "Cannot create \(scratch.path): \(error)")
    }

    func typecheck(_ fixture: URL) throws(VerificationFailure) -> (status: Int32, diagnostics: String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
        process.arguments = [
            "swiftc", "-typecheck", "-swift-version", "6",
            "-enable-upcoming-feature", "MemberImportVisibility",
            "-enable-upcoming-feature", "InternalImportsByDefault",
            "-enable-experimental-feature", "Lifetimes",
            "-I", products, "-I", URL(fileURLWithPath: products).appendingPathComponent("Modules").path,
            "-module-cache-path", scratch.appendingPathComponent("modules").path,
            fixture.path,
        ]
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        do {
            try process.run()
        } catch {
            throw VerificationFailure(description: "Cannot start swiftc for \(fixture.lastPathComponent): \(error)")
        }
        let output = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return (process.terminationStatus, String(decoding: output, as: UTF8.self))
    }

    let valid = try typecheck(fixtures.appendingPathComponent("Valid.swift"))
    guard valid.status == 0 else {
        throw VerificationFailure(description: "Valid client failed:\n\(valid.diagnostics)")
    }
    let contents: [URL]
    do {
        contents = try FileManager.default.contentsOfDirectory(at: fixtures, includingPropertiesForKeys: nil)
    } catch {
        throw VerificationFailure(description: "Cannot list \(fixtures.path): \(error)")
    }
    let invalid = contents.filter { $0.lastPathComponent.hasPrefix("Invalid") && $0.pathExtension == "swift" }
        .sorted { $0.lastPathComponent < $1.lastPathComponent }
    guard !invalid.isEmpty else {
        throw VerificationFailure(description: "No negative compiler fixtures were found")
    }
    for fixture in invalid {
        let source: String
        do {
            source = try String(contentsOf: fixture, encoding: .utf8)
        } catch {
            throw VerificationFailure(description: "Cannot read \(fixture.path): \(error)")
        }
        let prefix = "// expected-error: "
        guard let line = source.split(separator: "\n").first(where: { $0.hasPrefix(prefix) }) else {
            throw VerificationFailure(description: "Missing diagnostic expectation: \(fixture.path)")
        }
        let expected = String(line.dropFirst(prefix.count))
        let result = try typecheck(fixture)
        guard result.status != 0, result.diagnostics.contains(expected) else {
            throw VerificationFailure(description: "Unexpected result for \(fixture.lastPathComponent):\n\(result.diagnostics)")
        }
    }
    print("Temporal ownership boundary: valid client accepted; \(invalid.count) invalid programs rejected.")
}

do throws(VerificationFailure) {
    try verify()
} catch {
    FileHandle.standardError.write(Data("\(error)\n".utf8))
    exit(1)
}
