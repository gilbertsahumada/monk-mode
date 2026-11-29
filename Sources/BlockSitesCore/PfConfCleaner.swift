import Foundation

public enum PfConfCleaner {
    private static let anchorComment = "# NullMode anchor"
    private static let anchorDeclaration = "anchor \"com.nullmode\""
    private static let anchorLoad = "load anchor \"com.nullmode\""

    // Pre-rebrand (MonkMode) anchor lines. Stripped too so an upgraded
    // install never leaves a dangling `com.monkmode` reference in pf.conf.
    private static let legacyAnchorComment = NullModeConstants.legacyAnchorComment
    private static let legacyAnchorDeclaration = "anchor \"\(NullModeConstants.legacyPfAnchorName)\""
    private static let legacyAnchorLoad = "load anchor \"\(NullModeConstants.legacyPfAnchorName)\""

    /// Generates the pf.conf anchor lines that should be appended during blocking.
    public static func generateAnchorLines() -> String {
        return """

        \(anchorComment)
        \(anchorDeclaration)
        \(anchorLoad) from "/etc/pf.anchors/com.nullmode"

        """
    }

    /// Removes all NullMode (and legacy MonkMode) anchor references from pf.conf content.
    /// Returns the cleaned content, or nil if no changes were needed.
    public static func cleanPfConfContent(_ content: String) -> (cleaned: String, didChange: Bool) {
        let lines = content.components(separatedBy: .newlines)
        let cleanedLines = lines.filter { line in
            !line.contains(anchorComment) &&
            !line.contains(anchorDeclaration) &&
            !line.contains(anchorLoad) &&
            !line.contains(legacyAnchorComment) &&
            !line.contains(legacyAnchorDeclaration) &&
            !line.contains(legacyAnchorLoad)
        }

        let didChange = cleanedLines.count != lines.count
        return (cleanedLines.joined(separator: "\n"), didChange)
    }
}
