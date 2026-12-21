
import Foundation
import HealthKit
import Combine

@MainActor
final class HealthKitManager: ObservableObject {

    private let healthStore = HKHealthStore()

    @Published private(set) var isHealthKitAvailable = HKHealthStore.isHealthDataAvailable()
    @Published private(set) var hasHealthData = false
    @Published var exerciseMinutes: Double?
    @Published var walkingDistance: Double?
    @Published var steps: Double?
    @Published var activeCalories: Double?
    @Published var heartRate: Double?
    @Published var bodyMass: Double?
    @Published var isAuthorized = false
    private var observerQueries: [HKObserverQuery] = []
    private var isObserving = false

    func requestAuthorization() {
        guard HKHealthStore.isHealthDataAvailable() else {
            return
        }

        guard
            let stepsType = HKObjectType.quantityType(
                forIdentifier: .stepCount
            ),
            let caloriesType = HKObjectType.quantityType(
                forIdentifier: .activeEnergyBurned
            ),
            let heartRateType = HKObjectType.quantityType(
                forIdentifier: .heartRate
            ),
            let bodyMass = HKObjectType.quantityType(
                forIdentifier: .bodyMass
            )
        else {
            return
        }

        let readTypes: Set<HKObjectType> = [
            stepsType,
            caloriesType,
            heartRateType,
            bodyMass
        ]

        healthStore.requestAuthorization(
            toShare: [],
            read: readTypes
        ) { [weak self] success, error in

            guard error == nil else {
                print("HealthKit error: \(error!)")
                return
            }

            Task { @MainActor [weak self] in
                guard let self else { return }

                self.isAuthorized = success
                self.fetchTodayData()
            }
        }
    }
    
    
    // MARK: - HealthKit Observation

    func startObserving() {
        guard HKHealthStore.isHealthDataAvailable(),
              !isObserving else {
            return
        }

        isObserving = true

        let identifiers: [HKQuantityTypeIdentifier] = [
            .stepCount,
            .activeEnergyBurned,
            .heartRate,
            .bodyMass
        ]

        for identifier in identifiers {
            guard let type = HKQuantityType.quantityType(
                forIdentifier: identifier
            ) else {
                continue
            }

            let query = HKObserverQuery(
                sampleType: type,
                predicate: nil
            ) { [weak self] _, completionHandler, error in

                defer {
                    completionHandler()
                }

                guard error == nil else {
                    print("HealthKit observer error: \(error!)")
                    return
                }

                Task { @MainActor [weak self] in
                    self?.fetchTodayData()
                }
            }

            observerQueries.append(query)
            healthStore.execute(query)
            
            healthStore.enableBackgroundDelivery(
                for: type,
                frequency: .hourly
            ) { success, error in
                
                if let error {
                    print("Background delivery error: \(error)")
                    return
                }
                
                print("Background delivery enabled: \(success)")
            }
        }

        // Initiale Datenabfrage
        fetchTodayData()
    }


    func fetchTodayData() {
        fetchStatistics(
            identifier: .stepCount,
            unit: .count()
        ) { [weak self] value in
            self?.steps = value
        }

        fetchStatistics(
            identifier: .activeEnergyBurned,
            unit: .kilocalorie()
        ) { [weak self] value in
            self?.activeCalories = value
        }

        fetchStatistics(
            identifier: .heartRate,
            unit: HKUnit.count().unitDivided(by: .minute()),
            average: true
        ) { [weak self] value in
            self?.heartRate = value
        }
        
        fetchStatistics(
            identifier: .bodyMass,
            unit: .gramUnit(with: .kilo),
            average: true
        ) { [weak self] value in
            self?.bodyMass = value
        }
        
        fetchStatistics(
            identifier: .appleExerciseTime,
            unit: .minute()
        ) { [weak self] value in
            self?.exerciseMinutes = value
        }

        fetchStatistics(
            identifier: .distanceWalkingRunning,
            unit: .meter()
        ) { [weak self] value in
            self?.walkingDistance = value.map { $0 / 1000 }
        }

    }

    private func fetchStatistics(
        identifier: HKQuantityTypeIdentifier,
        unit: HKUnit,
        average: Bool = false,
        completion: @escaping (Double?) -> Void
    ) {
        guard let type = HKQuantityType.quantityType(
            forIdentifier: identifier
        ) else {
            completion(nil)
            return
        }

        let startOfDay = Calendar.current.startOfDay(for: Date())

        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )

        let options: HKStatisticsOptions = average
            ? .discreteAverage
            : .cumulativeSum

        let query = HKStatisticsQuery(
            quantityType: type,
            quantitySamplePredicate: predicate,
            options: options
        ) { _, statistics, _ in

            let quantity = average
                ? statistics?.averageQuantity()
                : statistics?.sumQuantity()

            let value = quantity?.doubleValue(for: unit)

            Task { @MainActor in
                completion(value)
            }
        }

        healthStore.execute(query)
    }
}
