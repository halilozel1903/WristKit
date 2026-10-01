import Foundation
import Testing
@testable import WristKit

@Suite("CrownStepping")
struct CrownSteppingTests {
    let halves = CrownStepping(range: 0...10, step: 0.5)

    @Test func snapsToTheNearestStep() {
        #expect(halves.snap(3.3) == 3.5)
        #expect(halves.snap(3.2) == 3.0)
        #expect(halves.snap(-4) == 0)
        #expect(halves.snap(12) == 10)
        #expect(halves.snap(.nan) == 0)
    }

    @Test func stepsAndClamps() {
        #expect(halves.stepped(2, by: 1) == 2.5)
        #expect(halves.stepped(2, by: -3) == 0.5)
        #expect(halves.stepped(9.5, by: 4) == 10)
        #expect(halves.stepped(0, by: -1) == 0)
        #expect(halves.stepped(5, by: .max) == 10)
        #expect(halves.canStep(5, by: 1))
        #expect(!halves.canStep(10, by: 1))
        #expect(!halves.canStep(0, by: -1))
    }

    @Test func removesFloatingPointNoise() {
        let tenths = CrownStepping(range: 0...1, step: 0.1)
        #expect(tenths.stepped(0.2, by: 1) == 0.3)
        #expect(tenths.snap(0.7000001) == 0.7)
        #expect(tenths.positionCount == 11)
    }

    @Test func upperBoundOffTheGrid() {
        let odd = CrownStepping(range: 1...10, step: 2)
        #expect(odd.lastIndex == 4)
        #expect(odd.snap(10) == 9)
        #expect(odd.stepped(9, by: 1) == 9)
        #expect(odd.value(atIndex: 2) == 5)
    }

    @Test func wrapsAround() {
        let minutes = CrownStepping(range: 0...59, step: 1, wraps: true)
        #expect(minutes.stepped(59, by: 1) == 0)
        #expect(minutes.stepped(0, by: -1) == 59)
        #expect(minutes.stepped(30, by: 125) == 35)
        #expect(minutes.snap(60) == 0)
        #expect(minutes.canStep(59, by: 1))
    }

    @Test func wrapIndex() {
        #expect(CrownStepping.wrap(-1, count: 60) == 59)
        #expect(CrownStepping.wrap(61, count: 60) == 1)
        #expect(CrownStepping.wrap(-121, count: 60) == 59)
        #expect(CrownStepping.wrap(3, count: 0) == 0)
    }

    @Test func continuousValues() {
        let continuous = CrownStepping(range: 0...1, step: 0)
        #expect(continuous.isContinuous)
        #expect(continuous.snap(0.123) == 0.123)
        #expect(continuous.snap(4) == 1)
        #expect(continuous.stepped(0.5, by: 3) == 0.5)
        #expect(continuous.canStep(0.5, by: 1))
        #expect(!continuous.canStep(1, by: 1))
        #expect(continuous.positionCount == 0)
    }

    @Test func sanitizesInput() {
        let inverted = CrownStepping(range: 5...Double.infinity, step: -2)
        #expect(inverted.range == 5...5)
        #expect(inverted.isContinuous)
        #expect(CrownStepping(range: 0...10, step: .nan).isContinuous)
    }

    @Test func fractionOfTheRange() {
        #expect(halves.fraction(of: 2.5) == 0.25)
        #expect(halves.fraction(of: 20) == 1)
        #expect(CrownStepping(range: 3...3).fraction(of: 3) == 0)
    }

    @Test func textUsesTheDecimalsOfTheStep() {
        #expect(halves.fractionDigits == 1)
        #expect(halves.text(for: 7.5) == "7.5")
        #expect(CrownStepping(range: 0...100, step: 5).text(for: 45) == "45")
        #expect(CrownStepping(range: 0...1, step: 0.25).fractionDigits == 2)
        #expect(CrownStepping(range: 0.5...3, step: 1).fractionDigits == 1)
        #expect(CrownStepping(range: -5...5, step: 0.5).text(for: -1.5) == "-1.5")
    }
}
