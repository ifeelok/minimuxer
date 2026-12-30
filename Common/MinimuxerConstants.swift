//
//  MinimuxerConstants.swift
//  Minimuxer
//
//  Created by Magesh K on 4/7/26.
//  Copyright © 2026 SideStore. All rights reserved.
//

import Foundation

public enum MinimuxerConstants {
    public static let lockdowndPort: UInt16 = 62078     // lockdown daemon port
    public static let remotePairingPort: UInt16 = 49152 // RemotePairing daemon port
    
    public static let appName = "minimuxer"

    public static let usbmuxdHost = "127.0.0.1"
    public static let usbmuxdPort: UInt16 = 27015       // usbmux daemon port
    public static let usbmuxdSocket = "\(usbmuxdHost):\(usbmuxdPort)"

    public static let empServerHost = "127.0.0.1"
    public static let empServerPort: UInt16 = 51820     // default EMProxy WireGuard loopback port
    
    public static let vpnHandshakeTimeoutNs: UInt64 = 10_000_000_000
    
    public static let deviceFetchTimeoutMs: UInt16 = 5000
    public static var defaultTCPProbeTimeoutMs: Int = 250
    
    public static let pkgPath = "PublicStaging"
    public static let usbmuxdEnvKey = "USBMUXD_SOCKET_ADDRESS"

    public static let pre17VersionsURL  = "https://raw.githubusercontent.com/jkcoxson/JitStreamer/master/versions.json"
    public static let ddiImageURL       = "https://raw.githubusercontent.com/doronz88/DeveloperDiskImage/refs/heads/main/PersonalizedImages/Xcode_iOS_DDI_Personalized/Image.dmg"
    public static let ddiTrustcacheURL  = "https://raw.githubusercontent.com/doronz88/DeveloperDiskImage/refs/heads/main/PersonalizedImages/Xcode_iOS_DDI_Personalized/Image.dmg.trustcache"
    public static let ddiManifestURL    = "https://raw.githubusercontent.com/doronz88/DeveloperDiskImage/refs/heads/main/PersonalizedImages/Xcode_iOS_DDI_Personalized/BuildManifest.plist"

    // WirelessPair Constants
    public static let defaultHostName = "SideStore"
    public static let defaultHostModel = "Mac17,7"
    public static let defaultBindPort: UInt16 = 0
    public static let defaultAdDomain = ""
    public static let remotePairingDaemonServiceType = "_remotepairing._tcp."
    public static let remotePairingPairableHostServiceType = "_remotepairing-pairable-host._tcp."
    public static let remotePairingManualPairingServiceType = "_remotepairing-manual-pairing._tcp."
    public static let defaultRPPairingFileName = "rp_pairing_file.plist"
    public static let rpPairingFileSuffix = "_rp.plist"

    // UsbmuxdProxyServer Constants
    public static let deviceAttach = "Attached"
    public static let deviceDetach = "Detached"
    public static let usbmuxMaxPacketBufferLength = 4095
    public static let usbmuxHeaderLen = 16

    // Sleep timeouts
    //
    // Heartbeat cadence. `heartbeat_get_marco(client, interval, &new)` treats `interval` as a
    // *timeout in seconds* to wait for the device's Marco, and returns the *interval in seconds*
    // the device wants between Marco/Polo exchanges — the SDK's own example (idevice
    // ffi/examples/heartbeat.c) sleeps nothing and uses `new_interval + 5` as the next timeout.
    // Before this, one number (1000) was used both as a 1s loop sleep and as a 1000s timeout, and
    // the device's answer (10) was fed straight back as the timeout, racing the device's own
    // 10s cadence into spurious HeartbeatTimeout errors.
    public static let heartbeatInterval: UInt64 = 10                // 默认/兜底间隔（秒）
    public static let heartbeatMarcoTimeoutMargin: UInt64 = 5       // Marco 超时余量（秒）
    public static let heartbeatFailureRetrySeconds: UInt64 = 5      // 失败后的重试间隔（秒）
    public static let heartbeatMaxIntervalSeconds: UInt64 = 60      // 采纳的设备值上限（秒）

    /// 采纳设备回传的间隔。0 表示没回，回落到默认；上限挡住 gateway 那个
    /// `newInterval > 0 ? newInterval : 1000` 的毫秒兜底值——否则保活会一觉睡 1000 秒。
    public static func heartbeatIntervalSeconds(fromDevice answered: UInt64) -> UInt64 {
        guard answered > 0 else { return heartbeatInterval }
        return min(answered, heartbeatMaxIntervalSeconds)
    }

    // Packet Configuration
    public static let maxPacketSize = 1024
    public static let packetHeaderLen = 16
}
