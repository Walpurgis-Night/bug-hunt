import Foundation
import Testing
@testable import GameCore

@Suite("制作記録には、本物の記録だけを載せる")
struct BugRecordTests {
    @Test("最大3件で、番号が重ならず、空の項目がない")
    func featuredRecords() {
        let records = BugRecord.featured
        #expect(records.count <= BugRecord.maxFeatured)
        #expect(Set(records.map(\.id)).count == records.count)
        for record in records {
            #expect(![record.title, record.problem, record.cause, record.fix].contains(""), "\(record.id)")
        }
    }

    @Test("載せた記録は、すべて docs/bug-log.md に「### B1」の形の見出しがある")
    func featuredRecordsExistInLog() throws {
        let root = URL(filePath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let log = try String(contentsOf: root.appending(path: "docs/bug-log.md"), encoding: .utf8)
        let ids = log.split(separator: "\n")
            .filter { $0.hasPrefix("### ") }
            .compactMap { $0.dropFirst(4).split(whereSeparator: { " 　：:".contains($0) }).first.map(String.init) }
        for record in BugRecord.featured {
            #expect(ids.contains(record.id), "\(record.id) が記録に無い")
        }
    }
}
