#!/usr/bin/env swift

import Foundation
import IOBluetooth
import IOKit

// MARK: - Battery Cache Management
func getBatteryCacheFile() -> String {
    return "/tmp/bluetooth_battery_cache.json"
}

func loadBatteryCache() -> [String: [String: Any]] {
    let cacheFile = getBatteryCacheFile()
    guard let data = try? Data(contentsOf: URL(fileURLWithPath: cacheFile)),
          let json = try? JSONSerialization.jsonObject(with: data) as? [String: [String: Any]] else {
        return [:]
    }
    return json
}

func saveBatteryCache(_ cache: [String: [String: Any]]) {
    let cacheFile = getBatteryCacheFile()
    guard let data = try? JSONSerialization.data(withJSONObject: cache, options: .prettyPrinted) else { return }
    try? data.write(to: URL(fileURLWithPath: cacheFile))
}

func updateBatteryCache(deviceName: String, batteryLevel: Int, source: String) {
    var cache = loadBatteryCache()
    let timestamp = Date().timeIntervalSince1970

    cache[deviceName] = [
        "battery": batteryLevel,
        "timestamp": timestamp,
        "source": source
    ]

    saveBatteryCache(cache)
}

func getCachedBatteryLevel(deviceName: String, maxAge: TimeInterval = 30) -> Int? {
    let cache = loadBatteryCache()
    guard let deviceInfo = cache[deviceName],
          let battery = deviceInfo["battery"] as? Int,
          let timestamp = deviceInfo["timestamp"] as? TimeInterval else {
        return nil
    }

    let age = Date().timeIntervalSince1970 - timestamp
    return age <= maxAge ? battery : nil
}

// MARK: - IORegistry Battery Detection for Apple HID Devices
func getIORegistryBatteryLevels() -> [String: Int] {
    var batteryLevels: [String: Int] = [:]

    var iterator: io_iterator_t = 0
    let result = IORegistryCreateIterator(kIOMainPortDefault, kIOServicePlane, IOOptionBits(kIORegistryIterateRecursively), &iterator)

    if result == KERN_SUCCESS {
        var service: io_object_t = IOIteratorNext(iterator)

        while service != 0 {
            var properties: Unmanaged<CFMutableDictionary>?
            let propResult = IORegistryEntryCreateCFProperties(service, &properties, kCFAllocatorDefault, 0)

            if propResult == KERN_SUCCESS, let props = properties?.takeRetainedValue() as? [String: Any] {
                // Check for battery information in HID devices
                if let product = props["Product"] as? String,
                   let batteryPercent = props["BatteryPercent"] as? Int {
                    batteryLevels[product] = batteryPercent

                    // Add alias for Magic Trackpad
                    if product.contains("Apple Internal Keyboard / Trackpad") {
                        batteryLevels["Magic Trackpad"] = batteryPercent
                    }
                }
            }

            IOObjectRelease(service)
            service = IOIteratorNext(iterator)
        }

        IOObjectRelease(iterator)
    }

    return batteryLevels
}

// MARK: - System Profiler Integration
func getSystemProfilerDevices() -> [String: String] {
    var deviceMapping: [String: String] = [:]

    let task = Process()
    task.launchPath = "/usr/sbin/system_profiler"
    task.arguments = ["SPBluetoothDataType"]

    let pipe = Pipe()
    task.standardOutput = pipe

    do {
        try task.run()
        task.waitUntilExit()

        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        let output = String(data: data, encoding: .utf8) ?? ""

        // Parse connected devices
        let lines = output.components(separatedBy: .newlines)
        var inConnectedSection = false
        var currentDevice = ""

        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)

            if trimmed == "Connected:" {
                inConnectedSection = true
                continue
            } else if trimmed == "Not Connected:" {
                inConnectedSection = false
                continue
            }

            if inConnectedSection {
                if trimmed.hasSuffix(":") && !trimmed.contains("Address:") {
                    currentDevice = String(trimmed.dropLast())
                } else if trimmed.hasPrefix("Address:") && !currentDevice.isEmpty {
                    let address = trimmed.replacingOccurrences(of: "Address:", with: "").trimmingCharacters(in: .whitespaces)
                    deviceMapping[currentDevice] = address
                    currentDevice = ""
                }
            }
        }
    } catch {
        // Silent fail
    }

    return deviceMapping
}


// MARK: - Enhanced Log Parsing for Non-Apple Devices
func getLogBatteryLevels() -> [String: Int] {
    var batteryLevels: [String: Int] = [:]

    // Try multiple log search strategies with shorter timeouts
    let searchStrategies = [
        ("subsystem == \"com.apple.bluetooth\" AND eventMessage CONTAINS \"Battery changed\"", "20m"),
    ]

    for (predicate, timespan) in searchStrategies {
        let task = Process()
        task.launchPath = "/usr/bin/log"
        task.arguments = [
            "show",
            "--predicate", predicate,
            "--info",
            "--last", timespan
        ]

        let pipe = Pipe()
        task.standardOutput = pipe
        task.standardError = Pipe()

        do {
            try task.run()

            // Set a shorter timeout for each search
            let timeoutDate = Date().addingTimeInterval(3.0) // 3 second timeout per search

            while task.isRunning && Date() < timeoutDate {
                Thread.sleep(forTimeInterval: 0.1)
            }

            if task.isRunning {
                task.terminate()
                task.waitUntilExit()
            }

            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            let output = String(data: data, encoding: .utf8) ?? ""

            // Parse log output for battery information - process in reverse order to get latest entries first
            let lines = output.components(separatedBy: .newlines)

            for line in lines {
                // Pattern 1: "device XX:XX:XX:XX:XX:XX, I XX%"
                if line.contains("device") && line.contains(", I ") && line.contains("%") {
                    let regex = try? NSRegularExpression(pattern: #"device ([a-fA-F0-9:]{17}), I (\d+)%"#, options: [])
                    if let match = regex?.firstMatch(in: line, options: [], range: NSRange(location: 0, length: line.utf16.count)),
                       match.numberOfRanges >= 3 {
                        let macRange = match.range(at: 1)
                        let batteryRange = match.range(at: 2)

                        if let macSwiftRange = Range(macRange, in: line),
                           let batterySwiftRange = Range(batteryRange, in: line) {
                            let macAddress = String(line[macSwiftRange])
                            let batteryStr = String(line[batterySwiftRange])

                            if let battery = Int(batteryStr) {
                                // Try to map MAC address to device name
                                if let deviceName = getDeviceNameFromMacAddress(macAddress) {
                                    // Only update if we don't have this device yet (first = latest)
                                    batteryLevels[deviceName] = battery
                                    updateBatteryCache(deviceName: deviceName, batteryLevel: battery, source: "bluetooth_logs")
                                }
                            }
                        }
                    }
                }
            }

            // If we found any battery levels, stop searching
            if !batteryLevels.isEmpty {
                break
            }
        } catch {
            // Continue to next strategy
            continue
        }
    }

    return batteryLevels
}

// Helper function to get device name from MAC address
func getDeviceNameFromMacAddress(_ macAddress: String) -> String? {
    guard let devices = IOBluetoothDevice.pairedDevices() else { return nil }
    let normalizedMacAddress = macAddress.replacingOccurrences(of: ":", with: "-").lowercased()

    for device in devices {
        if let btDevice = device as? IOBluetoothDevice,
           let deviceAddress = btDevice.addressString {
            if deviceAddress == normalizedMacAddress {
                return btDevice.name
            }
        }
    }
    return nil
}

// MARK: - Get Cached Battery Levels for All Known Devices
func getCachedBatteryLevels() -> [String: Int] {
    var batteryLevels: [String: Int] = [:]
    let cache = loadBatteryCache()

    for (deviceName, deviceInfo) in cache {
        if let battery = deviceInfo["battery"] as? Int,
           let timestamp = deviceInfo["timestamp"] as? TimeInterval {
            let age = Date().timeIntervalSince1970 - timestamp
            // Use cached data if it's less than 30 seconds old
            if age <= 30 {
                batteryLevels[deviceName] = battery
            }
        }
    }

    return batteryLevels
}

// MARK: - Main Function
func main() {
    var allBatteryLevels: [String: Int] = [:]

    // Method 1: Load cached battery levels first (for devices we've seen before)
    let cachedLevels = getCachedBatteryLevels()
    allBatteryLevels.merge(cachedLevels) { _, new in new }

    // Method 2: IORegistry (for Apple HID devices like trackpads, keyboards, mice) - Fast and reliable
    let ioRegistryLevels = getIORegistryBatteryLevels()
    for (deviceName, batteryLevel) in ioRegistryLevels {
        allBatteryLevels[deviceName] = batteryLevel
        // Update cache with fresh data
        updateBatteryCache(deviceName: deviceName, batteryLevel: batteryLevel, source: "ioregistry")
    }

    // Method 3: Log parsing for non-Apple devices (like Pixel Buds Pro)
    let logBatteryLevels = getLogBatteryLevels()
    for (deviceName, batteryLevel) in logBatteryLevels {
        allBatteryLevels[deviceName] = batteryLevel
        // Cache is already updated in getLogBatteryLevels()
    }

    // Method 4: For known connected devices without current data, check if we should use cached data
    let connectedDevices = getSystemProfilerDevices()
    for (deviceName, _) in connectedDevices {
        if allBatteryLevels[deviceName] == nil {
            // Use cached value if available
            if let cachedBattery = getCachedBatteryLevel(deviceName: deviceName) {
                allBatteryLevels[deviceName] = cachedBattery
            }
        }
    }

    // Output results in format: DeviceName:BatteryLevel%
    if allBatteryLevels.isEmpty {
        // Don't exit with error, just output nothing so bash script can handle it
        exit(0)
    }

    for (deviceName, batteryLevel) in allBatteryLevels.sorted(by: { $0.key < $1.key }) {
        print("\(deviceName):\(batteryLevel)%")
    }
}

// Run the main function
main()
