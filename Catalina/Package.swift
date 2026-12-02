// swift-tools-version: 5.5
import PackageDescription

let package = Package(
  name: "BoduareLabsMIDIGEN",
  platforms: [.macOS(.v10_15)],
  products: [.executable(name: "MIDIGEN", targets: ["MIDIGENApp"])],
  targets: [.executableTarget(name: "MIDIGENApp", path: "Sources/MIDIGENApp")]
)
