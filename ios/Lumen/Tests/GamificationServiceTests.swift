import Testing
import Foundation
@testable import Lumen

@Suite("GamificationService")
struct GamificationServiceTests {

    @Test("rewards 1 gem per minute, no bonus")
    func basicReward() {
        let svc = GamificationService()
        let earned = svc.reward(forDuration: 30 * 60, strict: false)
        #expect(earned == 30)
        #expect(svc.gems == 30)
    }

    @Test("strict mode adds 20% bonus")
    func strictBonus() {
        let svc = GamificationService()
        let earned = svc.reward(forDuration: 60 * 60, strict: true)
        #expect(earned == 60 + 12)
    }

    @Test("first session sets streak to 1")
    func firstStreak() {
        let svc = GamificationService()
        _ = svc.reward(forDuration: 600, strict: false)
        #expect(svc.currentStreak == 1)
        #expect(svc.longestStreak == 1)
    }
}
