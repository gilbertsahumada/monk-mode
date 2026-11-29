import XCTest
@testable import NullModeCore

/// Pins down the concrete values of `NullModeConstants` so accidental
/// renames or drifts between the app, enforcer, and install scripts are
/// caught at test time rather than in production.
final class ConstantsTests: XCTestCase {

    // MARK: - Marker

    func testMarkerValue() {
        XCTAssertEqual(NullModeConstants.marker, "# NULLMODE")
    }

    func testMarkerIsNonEmpty() {
        XCTAssertFalse(NullModeConstants.marker.isEmpty)
    }

    // MARK: - Daemon labels

    func testEnforcerDaemonLabel() {
        XCTAssertEqual(NullModeConstants.enforcerDaemonLabel, "com.nullmode.enforcer")
    }

    func testCleanupDaemonLabel() {
        XCTAssertEqual(NullModeConstants.cleanupDaemonLabel, "com.nullmode.cleanup")
    }

    func testDaemonLabelsAreDistinct() {
        XCTAssertNotEqual(NullModeConstants.enforcerDaemonLabel,
                          NullModeConstants.cleanupDaemonLabel)
    }

    // MARK: - Install paths

    func testEnforcerInstallPath() {
        XCTAssertEqual(NullModeConstants.enforcerInstallPath,
                       "/usr/local/bin/nullmode-enforcer")
    }

    func testEnforcerDaemonPlistPath() {
        XCTAssertEqual(NullModeConstants.enforcerDaemonPlistPath,
                       "/Library/LaunchDaemons/com.nullmode.enforcer.plist")
    }

    func testCleanupDaemonPlistPath() {
        XCTAssertEqual(NullModeConstants.cleanupDaemonPlistPath,
                       "/Library/LaunchDaemons/com.nullmode.cleanup.plist")
    }

    func testPlistPathContainsCorrespondingLabel() {
        XCTAssertTrue(NullModeConstants.enforcerDaemonPlistPath
            .contains(NullModeConstants.enforcerDaemonLabel))
        XCTAssertTrue(NullModeConstants.cleanupDaemonPlistPath
            .contains(NullModeConstants.cleanupDaemonLabel))
    }

    // MARK: - PF anchor

    func testPfAnchorName() {
        XCTAssertEqual(NullModeConstants.pfAnchorName, "com.nullmode")
    }

    func testPfAnchorPathEndsWithAnchorName() {
        XCTAssertTrue(NullModeConstants.pfAnchorPath.hasSuffix("com.nullmode"),
                      "pfAnchorPath should end with the anchor name, got \(NullModeConstants.pfAnchorPath)")
    }

    func testPfAnchorPath() {
        XCTAssertEqual(NullModeConstants.pfAnchorPath, "/etc/pf.anchors/com.nullmode")
    }

    // MARK: - System paths

    func testHostsPath() {
        XCTAssertEqual(NullModeConstants.hostsPath, "/etc/hosts")
    }

    func testPfConfPath() {
        XCTAssertEqual(NullModeConstants.pfConfPath, "/etc/pf.conf")
    }

    func testSupportDir() {
        XCTAssertEqual(NullModeConstants.supportDir,
                       "/Library/Application Support/NullMode")
    }

    // MARK: - Derived paths rooted in supportDir

    func testConfigFilePathUsesSupportDir() {
        XCTAssertTrue(NullModeConstants.configFilePath.hasPrefix(NullModeConstants.supportDir))
        XCTAssertTrue(NullModeConstants.configFilePath.hasSuffix("config.json"))
    }

    func testIpCachePathUsesSupportDir() {
        XCTAssertTrue(NullModeConstants.ipCachePath.hasPrefix(NullModeConstants.supportDir))
        XCTAssertTrue(NullModeConstants.ipCachePath.hasSuffix("ip_cache.json"))
    }

    func testHostsBackupPathUsesSupportDir() {
        XCTAssertTrue(NullModeConstants.hostsBackupPath.hasPrefix(NullModeConstants.supportDir))
        XCTAssertTrue(NullModeConstants.hostsBackupPath.hasSuffix("hosts.backup"))
    }

    func testStateFilePathUsesSupportDir() {
        XCTAssertTrue(NullModeConstants.stateFilePath.hasPrefix(NullModeConstants.supportDir))
    }

    func testEnforcerLogPathUsesSupportDir() {
        XCTAssertTrue(NullModeConstants.enforcerLogPath.hasPrefix(NullModeConstants.supportDir))
        XCTAssertTrue(NullModeConstants.enforcerLogPath.hasSuffix(".log"))
    }

    func testInstallLogPathUsesSupportDir() {
        XCTAssertTrue(NullModeConstants.installLogPath.hasPrefix(NullModeConstants.supportDir))
        XCTAssertTrue(NullModeConstants.installLogPath.hasSuffix(".log"))
    }

    // MARK: - All strings non-empty

    func testAllConstantsAreNonEmpty() {
        let all: [String] = [
            NullModeConstants.marker,
            NullModeConstants.enforcerDaemonLabel,
            NullModeConstants.cleanupDaemonLabel,
            NullModeConstants.pfAnchorName,
            NullModeConstants.supportDir,
            NullModeConstants.hostsPath,
            NullModeConstants.pfConfPath,
            NullModeConstants.pfAnchorPath,
            NullModeConstants.enforcerInstallPath,
            NullModeConstants.enforcerDaemonPlistPath,
            NullModeConstants.cleanupDaemonPlistPath,
            NullModeConstants.configFilePath,
            NullModeConstants.ipCachePath,
            NullModeConstants.hostsBackupPath,
            NullModeConstants.stateFilePath,
            NullModeConstants.enforcerLogPath,
            NullModeConstants.installLogPath
        ]
        for value in all {
            XCTAssertFalse(value.isEmpty, "constant should be non-empty")
        }
    }

    // MARK: - Legacy (MonkMode) identifiers

    /// These must stay pinned to the pre-rebrand values: they are what
    /// existing installs left on disk, and every cleanup path relies on them.
    func testLegacyIdentifiers() {
        XCTAssertEqual(NullModeConstants.legacyMarker, "# MONKMODE")
        XCTAssertEqual(NullModeConstants.legacyPfAnchorName, "com.monkmode")
        XCTAssertEqual(NullModeConstants.legacyPfAnchorPath, "/etc/pf.anchors/com.monkmode")
        XCTAssertEqual(NullModeConstants.legacySupportDir, "/Library/Application Support/MonkMode")
        XCTAssertEqual(NullModeConstants.legacyConfigFilePath, "/Library/Application Support/MonkMode/config.json")
        XCTAssertEqual(NullModeConstants.legacyEnforcerInstallPath, "/usr/local/bin/monkmode-enforcer")
        XCTAssertEqual(NullModeConstants.legacyEnforcerDaemonPlistPath, "/Library/LaunchDaemons/com.monkmode.enforcer.plist")
        XCTAssertEqual(NullModeConstants.legacyCleanupDaemonPlistPath, "/Library/LaunchDaemons/com.monkmode.cleanup.plist")
    }

    func testLegacyIdentifiersDifferFromCurrent() {
        XCTAssertNotEqual(NullModeConstants.legacyMarker, NullModeConstants.marker)
        XCTAssertNotEqual(NullModeConstants.legacyPfAnchorName, NullModeConstants.pfAnchorName)
        XCTAssertNotEqual(NullModeConstants.legacySupportDir, NullModeConstants.supportDir)
        XCTAssertNotEqual(NullModeConstants.legacyEnforcerDaemonPlistPath, NullModeConstants.enforcerDaemonPlistPath)
    }
}
