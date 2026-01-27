//
//  SymbiotTests.swift
//  SymbiotTests
//
//  Created by Michaela Masárová on 15/01/2026.
//

import XCTest
@testable import Symbiot

final class SymbiotTests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    func testExample() throws {
        // This is an example of a functional test case.
        // Use XCTAssert and related functions to verify your tests produce the correct results.
        // Any test you write for XCTest can be annotated as throws and async.
        // Mark your test throws to produce an unexpected failure when your test encounters an uncaught error.
        // Mark your test async to allow awaiting for asynchronous code to complete. Check the results with assertions afterwards.
    }

    func testPerformanceExample() throws {
        // This is an example of a performance test case.
        self.measure {
            // Put the code you want to measure the time of here.
        }
    }

    // MARK: - MoodColorCalculator

    func testMoodColorCalculator_whenHappinessIsClamped() throws {
        // Given
        let negative = MoodColorCalculator.calculateColor(from: -10)
        let over100 = MoodColorCalculator.calculateColor(from: 150)

        // Then
        XCTAssertGreaterThanOrEqual(negative.red, 0.0)
        XCTAssertLessThanOrEqual(negative.red, 1.0)
        XCTAssertGreaterThanOrEqual(over100.green, 0.0)
        XCTAssertLessThanOrEqual(over100.green, 1.0)
    }

    func testMoodColorCalculator_whenHappinessIsZero_returnsSadColor() throws {
        // Given
        let color = MoodColorCalculator.calculateColor(from: 0)

        // Then
        XCTAssertEqual(color.red, 0.1, accuracy: 0.0001)
        XCTAssertEqual(color.green, 0.2, accuracy: 0.0001)
        XCTAssertEqual(color.blue, 0.4, accuracy: 0.0001)
    }

    func testMoodColorCalculator_whenHappinessIsHundred_returnsHappyColor() throws {
        // Given
        let color = MoodColorCalculator.calculateColor(from: 100)

        // Then
        XCTAssertEqual(color.red, 1.0, accuracy: 0.0001)
        XCTAssertEqual(color.green, 0.9, accuracy: 0.0001)
        XCTAssertEqual(color.blue, 0.0, accuracy: 0.0001)
    }

    // MARK: - StressCalculator

    func testStressCalculator_whenAllStatsPerfect_stressIsZero() throws {
        // When
        let stress = StressCalculator.calculateStress(
            hunger: 100,
            energy: 100,
            happiness: 100,
            cleanliness: 100
        )

        // Then
        XCTAssertEqual(stress, 0.0, accuracy: 0.0001)
    }

    func testStressCalculator_whenAllStatsZero_stressIsHundred() throws {
        // When
        let stress = StressCalculator.calculateStress(
            hunger: 0,
            energy: 0,
            happiness: 0,
            cleanliness: 0
        )

        // Then
        XCTAssertEqual(stress, 100.0, accuracy: 0.0001)
    }

    func testStressCalculator_whenMixedStats_returnsWeightedAverage() throws {
        // Given / When
        // hunger 50, ostatní 100 -> (50 z každé složky * 0.25) = 12.5
        let stress = StressCalculator.calculateStress(
            hunger: 50,
            energy: 100,
            happiness: 100,
            cleanliness: 100
        )

        // Then
        XCTAssertEqual(stress, 12.5, accuracy: 0.0001)
    }

    // MARK: - StatDecayCalculator

    func testStatDecayCalculator_afterOneHour_appliesCorrectDecay() throws {
        // Given
        let oneHourAgo = Date().addingTimeInterval(-3600)
        let currentHunger: Double = 100
        let currentHygiene: Double = 100
        let currentHappiness: Double = 100

        // When
        let result = StatDecayCalculator.calculateDecayedStats(
            lastUpdateDate: oneHourAgo,
            currentHunger: currentHunger,
            currentHygiene: currentHygiene,
            currentHappiness: currentHappiness,
            isSleeping: false
        )

        // Then
        XCTAssertEqual(result.hunger, 95.0, accuracy: 0.2)     // ~5 % za hodinu
        XCTAssertEqual(result.hygiene, 98.0, accuracy: 0.2)    // ~2 % za hodinu
        XCTAssertEqual(result.happiness, 99.0, accuracy: 0.2)  // ~1 % za hodinu
    }

}
