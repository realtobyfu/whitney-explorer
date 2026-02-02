import ProjectDescription

let project = Project(
    name: "whitney-explorer",
    targets: [
        .target(
            name: "whitney-explorer",
            destinations: .iOS,
            product: .app,
            bundleId: "dev.tuist.whitney-explorer",
            infoPlist: .extendingDefault(
                with: [
                    "CFBundleDisplayName": "Whitney Explorer",
                    "UILaunchScreen": [
                        "UIColorName": "",
                        "UIImageName": "",
                    ],
                ]
            ),
            buildableFolders: [
                "whitney-explorer/Sources",
                "whitney-explorer/Resources",
            ],
            dependencies: []
        ),
        .target(
            name: "whitney-explorerTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "dev.tuist.whitney-explorerTests",
            infoPlist: .default,
            buildableFolders: [
                "whitney-explorer/Tests"
            ],
            dependencies: [.target(name: "whitney-explorer")]
        ),
    ]
)
