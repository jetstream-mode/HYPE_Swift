import Testing
@testable import HYPE_Swift

struct HGridLayoutTests {
    @Test func flatGridKeepsAddingRows() {
        let points = Array(HGridLayout(columns: 3, start: [10, 20, 0], spacing: [5, 7, 9]).prefix(7))
        #expect(points[0] == [10, 20, 0])
        #expect(points[2] == [20, 20, 0])
        #expect(points[3] == [10, 27, 0])
        #expect(points[6] == [10, 34, 0])
    }

    @Test func rowsStartNewLayers() {
        let grid = HGridLayout(columns: 2, rows: 2, spacing: [1, 1, 10])
        #expect(grid.point(at: 3) == [1, 1, 0])
        #expect(grid.point(at: 4) == [0, 0, 10])
        #expect(grid.point(at: 9) == [1, 0, 20])
    }

    @Test func nextContinuesFromCurrentIndex() {
        var grid = HGridLayout(columns: 4, spacing: [1, 1, 1])
        grid.currentIndex = 5
        #expect(grid.next() == [1, 1, 0])
        #expect(grid.currentIndex == 6)
    }

    @Test func tooFewColumnsCountAsOne() {
        #expect(HGridLayout(columns: 0, spacing: [1, 1, 1]).point(at: 2) == [0, 2, 0])
    }
}
