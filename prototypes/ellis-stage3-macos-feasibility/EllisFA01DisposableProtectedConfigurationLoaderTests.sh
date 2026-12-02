#!/bin/bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

cat > "$TMP/DisposableProtectedConfigurationLoader.swift" <<'SWIFT'
import Foundation
import CryptoKit
import Darwin

enum LoaderError: Error, Equatable {
    case missing
    case unsafePath
    case unsafeMetadata
    case malformed
    case invalidSignature
    case installationMismatch
    case digestMismatch
}

struct Record: Codable {
    let installationID: String
    let permittedOperation: String
}

struct Envelope: Codable {
    let record: Record
    let signatureDER: Data
}

struct Authority: Codable {
    let publicKey: Data
    let installationID: String
    let canonicalDigest: Data
}

struct Trust {
    let publicKey: P256.Signing.PublicKey
    let installationID: String
    let digest: Data
}

enum DisposableLoader {
    static func canonical(_ record: Record) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(record)
    }

    static func readRegularFile(
        directoryFD: Int32,
        name: String,
        expectedOwner: uid_t
    ) throws -> Data {
        guard !name.isEmpty,
              name != ".",
              name != "..",
              !name.contains("/") else {
            throw LoaderError.unsafePath
        }

        let fd = openat(
            directoryFD,
            name,
            O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK
        )

        guard fd >= 0 else {
            if errno == ENOENT {
                throw LoaderError.missing
            }
            throw LoaderError.unsafePath
        }

        defer { close(fd) }

        var metadata = stat()

        guard fstat(fd, &metadata) == 0 else {
            throw LoaderError.unsafeMetadata
        }

        guard (metadata.st_mode & mode_t(S_IFMT)) == mode_t(S_IFREG),
              metadata.st_uid == expectedOwner,
              metadata.st_nlink == 1,
              metadata.st_size >= 0,
              metadata.st_size <= 65536,
              (metadata.st_mode & 0o022) == 0 else {
            throw LoaderError.unsafeMetadata
        }

        var bytes = Data()
        var buffer = [UInt8](repeating: 0, count: 4096)

        while true {
            let count = read(fd, &buffer, buffer.count)

            if count < 0 {
                if errno == EINTR { continue }
                throw LoaderError.unsafeMetadata
            }

            if count == 0 { break }

            guard bytes.count + count <= 65536 else {
                throw LoaderError.unsafeMetadata
            }

            bytes.append(contentsOf: buffer.prefix(count))
        }

        var finalMetadata = stat()

        guard fstat(fd, &finalMetadata) == 0,
              finalMetadata.st_dev == metadata.st_dev,
              finalMetadata.st_ino == metadata.st_ino,
              finalMetadata.st_size == metadata.st_size,
              finalMetadata.st_mtimespec.tv_sec ==
                  metadata.st_mtimespec.tv_sec,
              finalMetadata.st_mtimespec.tv_nsec ==
                  metadata.st_mtimespec.tv_nsec else {
            throw LoaderError.unsafeMetadata
        }

        return bytes
    }

    static func load(
        directory: URL,
        expectedOwner: uid_t
    ) throws -> Record {
        let fd = open(
            directory.path,
            O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC
        )

        guard fd >= 0 else {
            throw LoaderError.unsafePath
        }

        defer { close(fd) }

        var metadata = stat()

        guard fstat(fd, &metadata) == 0,
              (metadata.st_mode & mode_t(S_IFMT)) == mode_t(S_IFDIR),
              metadata.st_uid == expectedOwner,
              (metadata.st_mode & 0o022) == 0 else {
            throw LoaderError.unsafeMetadata
        }

        let authorityData = try readRegularFile(
            directoryFD: fd,
            name: "authority.json",
            expectedOwner: expectedOwner
        )

        let envelopeData = try readRegularFile(
            directoryFD: fd,
            name: "configuration.json",
            expectedOwner: expectedOwner
        )

        let authority: Authority
        let envelope: Envelope

        do {
            authority = try JSONDecoder().decode(
                Authority.self,
                from: authorityData
            )

            envelope = try JSONDecoder().decode(
                Envelope.self,
                from: envelopeData
            )
        } catch {
            throw LoaderError.malformed
        }

        guard !authority.installationID.isEmpty,
              authority.canonicalDigest.count == 32,
              let publicKey = try? P256.Signing.PublicKey(
                rawRepresentation: authority.publicKey
              ) else {
            throw LoaderError.malformed
        }

        let trust = Trust(
            publicKey: publicKey,
            installationID: authority.installationID,
            digest: authority.canonicalDigest
        )

        guard envelope.record.installationID == trust.installationID,
              envelope.record.permittedOperation == "validate" else {
            throw LoaderError.installationMismatch
        }

        let canonical = try canonical(envelope.record)

        guard let signature = try? P256.Signing.ECDSASignature(
            derRepresentation: envelope.signatureDER
        ),
        trust.publicKey.isValidSignature(
            signature,
            for: canonical
        ) else {
            throw LoaderError.invalidSignature
        }

        guard Data(SHA256.hash(data: canonical)) == trust.digest else {
            throw LoaderError.digestMismatch
        }

        return envelope.record
    }
}

@main
struct DisposableProtectedConfigurationLoaderTests {
    static var passed = 0

    static func pass(_ name: String) {
        passed += 1
        print("PASS: \(name)")
    }

    static func reject(
        _ expected: LoaderError,
        _ name: String,
        _ action: () throws -> Void
    ) {
        do {
            try action()
            fatalError("FAIL: \(name)")
        } catch let error as LoaderError {
            guard error == expected else {
                fatalError("FAIL: \(name): \(error)")
            }
            pass(name)
        } catch {
            fatalError("FAIL: \(name): \(error)")
        }
    }

    static func main() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)

        let directory = root.appendingPathComponent("protected")

        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )

        defer {
            try? FileManager.default.removeItem(at: root)
        }

        let authorityKey = P256.Signing.PrivateKey()
        let attackerKey = P256.Signing.PrivateKey()

        let record = Record(
            installationID: "disposable-installation",
            permittedOperation: "validate"
        )

        let canonical = try DisposableLoader.canonical(record)
        let signature = try authorityKey.signature(for: canonical)

        let authorityURL = directory.appendingPathComponent("authority.json")
        let envelopeURL = directory.appendingPathComponent("configuration.json")

        let authority = Authority(
            publicKey: authorityKey.publicKey.rawRepresentation,
            installationID: record.installationID,
            canonicalDigest: Data(SHA256.hash(data: canonical))
        )

        let envelope = Envelope(
            record: record,
            signatureDER: signature.derRepresentation
        )

        func write<T: Encodable>(_ value: T, to url: URL) throws {
            let data = try JSONEncoder().encode(value)
            try data.write(to: url, options: .atomic)
            guard chmod(url.path, 0o600) == 0 else {
                fatalError("FAIL: disposable chmod")
            }
        }

        func load() throws {
            _ = try DisposableLoader.load(
                directory: directory,
                expectedOwner: getuid()
            )
        }

        reject(.missing, "missing authority fails closed") {
            try load()
        }

        try write(authority, to: authorityURL)

        reject(.missing, "missing signed record fails closed") {
            try load()
        }

        try write(envelope, to: envelopeURL)

        try load()
        pass("independently supplied disposable trust accepted")

        reject(.unsafeMetadata, "authority file owner mismatch rejected") {
            let fd = open(
                directory.path,
                O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC
            )
            guard fd >= 0 else {
                fatalError("FAIL: owner mismatch setup")
            }
            defer { close(fd) }

            _ = try DisposableLoader.readRegularFile(
                directoryFD: fd,
                name: "authority.json",
                expectedOwner: getuid() == 0 ? 1 : 0
            )
        }

        reject(.unsafeMetadata, "configuration file owner mismatch rejected") {
            let fd = open(
                directory.path,
                O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC
            )
            guard fd >= 0 else {
                fatalError("FAIL: owner mismatch setup")
            }
            defer { close(fd) }

            _ = try DisposableLoader.readRegularFile(
                directoryFD: fd,
                name: "configuration.json",
                expectedOwner: getuid() == 0 ? 1 : 0
            )
        }

        let forged = Envelope(
            record: record,
            signatureDER: try attackerKey.signature(
                for: canonical
            ).derRepresentation
        )

        try write(forged, to: envelopeURL)

        reject(.invalidSignature, "forged signature rejected") {
            try load()
        }

        try write(envelope, to: envelopeURL)

        let wrongInstallation = Authority(
            publicKey: authority.publicKey,
            installationID: "different-installation",
            canonicalDigest: authority.canonicalDigest
        )

        try write(wrongInstallation, to: authorityURL)

        reject(.installationMismatch, "installation mismatch rejected") {
            try load()
        }

        let wrongDigest = Authority(
            publicKey: authority.publicKey,
            installationID: authority.installationID,
            canonicalDigest: Data(repeating: 0, count: 32)
        )

        try write(wrongDigest, to: authorityURL)

        reject(.digestMismatch, "digest mismatch rejected") {
            try load()
        }

        try write(authority, to: authorityURL)

        let unauthorizedRecord = Record(
            installationID: record.installationID,
            permittedOperation: "mutate"
        )

        let unauthorizedBytes = try DisposableLoader.canonical(
            unauthorizedRecord
        )

        let unauthorizedEnvelope = Envelope(
            record: unauthorizedRecord,
            signatureDER: try authorityKey.signature(
                for: unauthorizedBytes
            ).derRepresentation
        )

        try write(unauthorizedEnvelope, to: envelopeURL)

        reject(.installationMismatch, "unauthorized operation rejected") {
            try load()
        }

        try write(envelope, to: envelopeURL)

        try Data("malformed".utf8).write(
            to: authorityURL,
            options: .atomic
        )

        reject(.malformed, "malformed authority rejected") {
            try load()
        }

        try write(authority, to: authorityURL)

        guard chmod(authorityURL.path, 0o666) == 0 else {
            fatalError("FAIL: unsafe-mode setup")
        }

        reject(.unsafeMetadata, "unsafe file permissions rejected") {
            try load()
        }

        try write(authority, to: authorityURL)

        try FileManager.default.removeItem(at: envelopeURL)

        try FileManager.default.createSymbolicLink(
            at: envelopeURL,
            withDestinationURL: authorityURL
        )

        reject(.unsafePath, "symlink substitution rejected") {
            try load()
        }

        try FileManager.default.removeItem(at: envelopeURL)
        try write(envelope, to: envelopeURL)

        try load()
        pass("fresh loader invocation validates persisted disposable fixtures")

        print("ALL \(passed) DISPOSABLE LOADER ASSERTIONS PASSED")
        print("OS_PROTECTED_CONFIGURATION=NOT_ESTABLISHED")
        print("PRODUCTION_TRUST=NOT_PROVISIONED")
        print("PRIVILEGED_OPERATIONS=NOT_ATTEMPTED")
    }
}
SWIFT

xcrun swiftc -parse-as-library \
  "$TMP/DisposableProtectedConfigurationLoader.swift" \
  -o "$TMP/DisposableProtectedConfigurationLoaderTests"

"$TMP/DisposableProtectedConfigurationLoaderTests"

printf '\n=== DISPOSABLE VALIDATION COMPLETE ===\n'
printf '%s\n' \
  'DISPOSABLE_LOADER_TESTS=PASSED' \
  'PRODUCTION_DAEMON_SOURCE=UNCHANGED' \
  'OS_PROTECTED_CONFIGURATION=NOT_ESTABLISHED' \
  'PRODUCTION_TRUST=NOT_PROVISIONED' \
  'PRIVILEGED_OPERATIONS=NOT_ATTEMPTED' \
  'FA01=OPEN' \
  'CORRIDOR_17=OPEN'
