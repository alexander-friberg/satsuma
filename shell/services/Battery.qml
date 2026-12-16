pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

// Battery state, health and power profile (design doc §3.3, cards.md → Battery
// card). Data only: no visuals. Values come from UPower and power-profiles-daemon
// through Quickshell; charge cycles from sysfs, because UPower's Quickshell type
// doesn't carry them.
//
// Without a battery `present` is false, the numbers are 0 and `cycles` is -1; the
// shell then hides the battery (§3.3).
Singleton {
    id: root

    // The laptop battery, or null. Pure part for tests: anything with
    // isLaptopBattery and isPresent.
    function findBattery(devices: var): var {
        return devices.find(d => d.isLaptopBattery && d.isPresent) ?? null;
    }

    // Through a `var`: the UPower module's type info doesn't declare its dependency
    // on Quickshell core, so qmllint can't see ObjectModel.values on it directly.
    readonly property var deviceModel: UPower.devices
    readonly property var device: root.findBattery(root.deviceModel.values)
    readonly property bool present: root.device !== null

    // 0–1.
    readonly property real level: root.present ? root.device.percentage : 0
    readonly property bool charging: root.present
        && (root.device.state === UPowerDeviceState.Charging
            || root.device.state === UPowerDeviceState.PendingCharge)
    readonly property bool full: root.present && root.device.state === UPowerDeviceState.FullyCharged
    // Under 15% (design doc §3.3: batteryLow color under 15%).
    readonly property real lowLevel: 0.15
    readonly property bool low: root.present && root.level < root.lowLevel

    // Seconds; 0 when unknown or not applicable.
    readonly property real timeToEmpty: root.present ? root.device.timeToEmpty : 0
    readonly property real timeToFull: root.present ? root.device.timeToFull : 0

    // Health: full capacity ÷ design capacity, 0–1; -1 when the hardware doesn't
    // report it. Capacities in Wh (design capacity follows from the two).
    readonly property real health: root.present && root.device.healthSupported
        ? root.device.healthPercentage / 100 : -1
    readonly property real capacity: root.present ? root.device.energyCapacity : 0
    readonly property real designCapacity: root.health > 0 ? root.capacity / root.health : 0
    // Charge cycles; -1 when not reported (cards.md: hide the row then). sysfs
    // reports 0 on hardware without a counter, so 0 counts as "not reported".
    readonly property int cycles: {
        const n = parseInt(cycleFile.text());
        return root.present && n > 0 ? n : -1;
    }

    FileView {
        id: cycleFile

        path: root.present ? "/sys/class/power_supply/" + root.device.nativePath + "/cycle_count" : ""
        printErrors: false
    }

    // sysfs doesn't notify changes: re-read when the charge moves.
    onLevelChanged: cycleFile.reload()

    // Power profiles (power-profiles-daemon), by its names: "power-saver",
    // "balanced", "performance" (only where the hardware has it).
    readonly property var profiles: PowerProfiles.hasPerformanceProfile
        ? ["power-saver", "balanced", "performance"] : ["power-saver", "balanced"]
    readonly property string profile: root.profileName(PowerProfiles.profile)

    function profileName(p: int): string {
        return p === PowerProfile.PowerSaver ? "power-saver"
             : p === PowerProfile.Performance ? "performance"
             : "balanced";
    }

    function setProfile(name: string): void {
        if (!root.profiles.includes(name))
            return;
        PowerProfiles.profile = name === "power-saver" ? PowerProfile.PowerSaver
                              : name === "performance" ? PowerProfile.Performance
                              : PowerProfile.Balanced;
    }
}
