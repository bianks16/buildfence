import Foundation

// MARK: - Rails, brackets, screws and post caps

struct RailFixingResult {
    var rails: Int
    var brackets: Int
    var screws: Int
    var postCaps: Int
}

enum RailFixingEngine {

    static func compute(railsPerSection: Int,
                        sectionCount: Int,
                        postCount: Int,
                        picketCount: Int) -> RailFixingResult {
        let rps = max(1, railsPerSection)
        let sections = max(0, sectionCount)
        let rails = rps * sections
        let brackets = rails * 2                    // both ends of every rail
        // 4 screws per bracket + 2 per picket fixing (pickets attach to rails).
        let screws = brackets * 4 + picketCount * 2
        let caps = max(0, postCount)
        return RailFixingResult(rails: rails, brackets: brackets, screws: screws, postCaps: caps)
    }
}
