import Foundation

public enum NullModeConstants {
    public static let marker = "# NULLMODE"

    public static let enforcerDaemonLabel = "com.nullmode.enforcer"
    public static let cleanupDaemonLabel = "com.nullmode.cleanup"

    public static let pfAnchorName = "com.nullmode"

    public static let supportDir = "/Library/Application Support/NullMode"
    public static let hostsPath = "/etc/hosts"
    public static let pfConfPath = "/etc/pf.conf"
    public static let pfAnchorPath = "/etc/pf.anchors/com.nullmode"

    public static let enforcerInstallPath = "/usr/local/bin/nullmode-enforcer"
    public static let enforcerDaemonPlistPath = "/Library/LaunchDaemons/com.nullmode.enforcer.plist"
    public static let cleanupDaemonPlistPath = "/Library/LaunchDaemons/com.nullmode.cleanup.plist"

    public static let configFilePath = "\(supportDir)/config.json"
    public static let ipCachePath = "\(supportDir)/ip_cache.json"
    public static let hostsBackupPath = "\(supportDir)/hosts.backup"
    public static let stateFilePath = "\(supportDir)/enforcer_state.json"
    public static let enforcerLogPath = "\(supportDir)/enforcer.log"
    public static let installLogPath = "\(supportDir)/install.log"

    // MARK: - Legacy (MonkMode) identifiers
    //
    // The app shipped as "MonkMode" before the Null Mode rebrand. Installs
    // from that era left daemons, binaries, a pf anchor and hosts entries
    // under these names. Every cleanup path (install pre-sweep, recovery,
    // uninstall.sh) must also remove them so an upgrading user is never
    // left with orphaned `com.monkmode.*` daemons.

    public static let legacyMarker = "# MONKMODE"
    public static let legacyPfAnchorName = "com.monkmode"
    public static let legacyPfAnchorPath = "/etc/pf.anchors/com.monkmode"
    public static let legacySupportDir = "/Library/Application Support/MonkMode"
    public static let legacyConfigFilePath = "\(legacySupportDir)/config.json"
    public static let legacyEnforcerInstallPath = "/usr/local/bin/monkmode-enforcer"
    public static let legacyEnforcerDaemonPlistPath = "/Library/LaunchDaemons/com.monkmode.enforcer.plist"
    public static let legacyCleanupDaemonPlistPath = "/Library/LaunchDaemons/com.monkmode.cleanup.plist"
    public static let legacyAnchorComment = "# MonkMode anchor"
}
