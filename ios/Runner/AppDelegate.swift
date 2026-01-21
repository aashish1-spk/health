import Flutter
import HealthKit
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var healthStore = HKHealthStore()
  
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    
    guard let controller = window?.rootViewController as? FlutterViewController else {
      print("ERROR: Could not get FlutterViewController")
      return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    
    let stepsChannel = FlutterMethodChannel(
      name: "com.example.healthkit/steps",
      binaryMessenger: controller.binaryMessenger
    )
    
    print("DEBUG: Setting up method channel: com.example.healthkit/steps")
    
    stepsChannel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
      print("DEBUG: Method called: \(call.method)")
      
      switch call.method {
      case "requestPermission":
        print("DEBUG: Handling requestPermission")
        self?.requestHealthKitPermission(result: result)
      case "getTodaySteps":
        print("DEBUG: Handling getTodaySteps")
        self?.getTodaySteps(result: result)
      default:
        print("ERROR: Unknown method: \(call.method)")
        result(FlutterMethodNotImplemented)
      }
    }
    
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
  
  private func requestHealthKitPermission(result: @escaping FlutterResult) {
    print("DEBUG: requestHealthKitPermission called")
    
    guard HKHealthStore.isHealthDataAvailable() else {
      print("ERROR: HealthKit not available on this device")
      result(false)
      return
    }
    
    let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
    
    print("DEBUG: Requesting HealthKit authorization for step count")
    print("DEBUG: HealthStore: \(healthStore)")
    
    healthStore.requestAuthorization(toShare: [], read: [stepType]) { [weak self] success, error in
      DispatchQueue.main.async {
        print("DEBUG: Authorization callback - success: \(success)")
        if let error = error {
          print("ERROR: Authorization error: \(error.localizedDescription)")
        }
        result(success)
      }
    }
  }
  
  private func getTodaySteps(result: @escaping FlutterResult) {
    print("DEBUG: getTodaySteps called")
    
    let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
    
    let calendar = Calendar.current
    let startOfDay = calendar.startOfDay(for: Date())
    let endOfDay = Date()
    
    print("DEBUG: Querying steps from \(startOfDay) to \(endOfDay)")
    
    let predicate = HKQuery.predicateForSamples(
      withStart: startOfDay,
      end: endOfDay,
      options: .strictStartDate
    )
    
    let query = HKStatisticsQuery(
      quantityType: stepType,
      quantitySamplePredicate: predicate,
      options: .cumulativeSum
    ) { _, queryResult, error in
      DispatchQueue.main.async {
        var steps: Int = 0
        if let queryResult = queryResult,
           let sum = queryResult.sumQuantity() {
          steps = Int(sum.doubleValue(for: HKUnit.count()))
          print("DEBUG: Steps fetched: \(steps)")
        } else {
          print("ERROR: Query failed - \(String(describing: error))")
        }
        result(steps)
      }
    }
    
    healthStore.execute(query)
  }
}
