// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "BoduareLabsMIDIGEN",
  platforms: [.macOS(.v13)],
  products: [
    .executable(name: "MIDIGEN", targets: ["MIDIGENApp"])
  ],
  targets: [
    .executableTarget(
      name: "MIDIGENApp",
      path: "Sources/MIDIGENApp"
    )
  ]
)
