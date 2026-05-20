#!/bin/bash
set -e

YYMODEL_VERSION="1.0.4"
YYMODEL_REPO="https://github.com/ibireme/YYModel.git"
SPM_REPO_NAME="YYModel-SPM"
OUTPUT_DIR="$(pwd)/$SPM_REPO_NAME"

echo "🔧 Creating YYModel SPM wrapper..."
echo "   Version: $YYMODEL_VERSION"
echo "   Output:  $OUTPUT_DIR"
echo ""

# ---------------------------------------------------------------------------
# Cleanup & scaffold
# ---------------------------------------------------------------------------
rm -rf "$OUTPUT_DIR"
mkdir -p "$OUTPUT_DIR/Sources/YYModel"

# ---------------------------------------------------------------------------
# Clone original YYModel at the exact tag
# ---------------------------------------------------------------------------
TEMP_CLONE="/tmp/YYModel-clone-$$"
echo "📥 Cloning ibireme/YYModel @ $YYMODEL_VERSION..."
git clone --depth 1 --branch "$YYMODEL_VERSION" "$YYMODEL_REPO" "$TEMP_CLONE"

# ---------------------------------------------------------------------------
# Copy sources
# ---------------------------------------------------------------------------
echo "📂 Copying source files..."
cp "$TEMP_CLONE/YYModel/"*.{h,m} "$OUTPUT_DIR/Sources/YYModel/"
rm -rf "$TEMP_CLONE"

SOURCE_FILES=$(ls "$OUTPUT_DIR/Sources/YYModel/")
echo "   Copied: $(echo "$SOURCE_FILES" | tr '\n' ' ')"

# ---------------------------------------------------------------------------
# Package.swift
# ---------------------------------------------------------------------------
echo "📦 Generating Package.swift..."
cat > "$OUTPUT_DIR/Package.swift" << 'EOF'
// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "YYModel",
    platforms: [
        .iOS(.v12),
        .macOS(.v10_13),
        .watchOS(.v4),
        .tvOS(.v12)
    ],
    products: [
        .library(
            name: "YYModel",
            targets: ["YYModel"]
        )
    ],
    targets: [
        .target(
            name: "YYModel",
            path: "Sources/YYModel",
            publicHeadersPath: ".",
            cSettings: [
                .headerSearchPath("."),
            ],
            linkerSettings: [
                .linkedFramework("Foundation"),
                .linkedFramework("CoreFoundation")
            ]
        )
    ]
)
EOF

# ---------------------------------------------------------------------------
# README.md
# ---------------------------------------------------------------------------
echo "📝 Generating README.md..."
cat > "$OUTPUT_DIR/README.md" << EOF
# YYModel SPM

Swift Package Manager wrapper for [YYModel](https://github.com/ibireme/YYModel) **v${YYMODEL_VERSION}** — a high-performance model framework for iOS/macOS/watchOS/tvOS.

> Original library by [ibireme](https://github.com/ibireme). This package contains no modifications to the source code.

---

## Why this exists

YYModel is distributed via CocoaPods only. This repository vendors the original Objective-C sources at tag \`${YYMODEL_VERSION}\` and exposes them as a Swift Package so projects using SPM can integrate YYModel without maintaining a CocoaPods workflow.

---

## Requirements

| Platform | Minimum version |
|----------|----------------|
| iOS      | 12.0           |
| macOS    | 10.13          |
| watchOS  | 4.0            |
| tvOS     | 12.0           |

---

## Installation

### Swift Package Manager (Xcode)

1. **File → Add Package Dependencies...**
2. Enter the repository URL:
   \`\`\`
   https://github.com/rbrovko/YYModel-SPM.git
   \`\`\`
3. Select version **${YYMODEL_VERSION}** (or **Up to Next Major**).
4. Add **YYModel** to your target.

### Package.swift

\`\`\`swift
dependencies: [
    .package(url: "https://github.com/rbrovko/YYModel-SPM.git", from: "${YYMODEL_VERSION}")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            .product(name: "YYModel", package: "YYModel-SPM")
        ]
    )
]
\`\`\`

---

## Usage

\`\`\`objc
// Objective-C
#import <YYModel/YYModel.h>

@interface User : NSObject
@property (nonatomic, copy) NSString *name;
@property (nonatomic, assign) NSInteger age;
@end

NSDictionary *json = @{ @"name": @"Alice", @"age": @30 };
User *user = [User yy_modelWithDictionary:json];
\`\`\`

\`\`\`swift
// Swift — import the module and call ObjC API
import YYModel

let json: [String: Any] = ["name": "Alice", "age": 30]
let user = User.yy_model(with: json)
\`\`\`

---

## Versioning

This wrapper follows YYModel's own version tags. The source files vendored here are fetched verbatim from:

\`\`\`
${YYMODEL_REPO}  tag: ${YYMODEL_VERSION}
\`\`\`

To update to a new YYModel release, re-run \`create_yymodel_spm.sh\` with the new version and push a matching git tag.

---

## License

YYModel is released under the **MIT License**. See [LICENSE](https://github.com/ibireme/YYModel/blob/master/LICENSE) in the original repository.
EOF

# ---------------------------------------------------------------------------
# .gitignore
# ---------------------------------------------------------------------------
cat > "$OUTPUT_DIR/.gitignore" << 'EOF'
.DS_Store
.build/
*.xcodeproj/
xcuserdata/
*.resolved
EOF

# ---------------------------------------------------------------------------
# Init git repo
# ---------------------------------------------------------------------------
echo ""
echo "🗂  Initialising git repository..."
cd "$OUTPUT_DIR"
git init -q
git add .
git commit -q -m "chore: add YYModel $YYMODEL_VERSION SPM wrapper"
git tag "$YYMODEL_VERSION"

echo ""
echo "✅ Done! Repository created at: $OUTPUT_DIR"
echo ""
echo "📋 Contents:"
find "$OUTPUT_DIR" -not -path '*/.git/*' | sort | sed "s|$OUTPUT_DIR||" | sed 's|^/||' | awk '{print "   " $0}'
echo ""
echo "🎯 Next steps:"
echo "   1. Create a new GitHub repo named 'YYModel-SPM' under your org"
echo "   2. Push:"
echo ""
echo "      cd $OUTPUT_DIR"
echo "      git remote add origin https://github.com/rbrovko/YYModel-SPM.git"
echo "      git push -u origin main"
echo "      git push origin $YYMODEL_VERSION"
echo ""
echo "   3. Update create_release.sh — replace the YYModel SPM_DEPS entry:"
echo "      \"YYModel|https://github.com/rbrovko/YYModel-SPM.git|from:$YYMODEL_VERSION\""
