# YYModel SPM

Swift Package Manager wrapper for [YYModel](https://github.com/ibireme/YYModel) **v1.0.4** — a high-performance model framework for iOS/macOS/watchOS/tvOS.

> Original library by [ibireme](https://github.com/ibireme). This package contains no modifications to the source code.

---

## Why this exists

YYModel is distributed via CocoaPods only. This repository vendors the original Objective-C sources at tag `1.0.4` and exposes them as a Swift Package so projects using SPM can integrate YYModel without maintaining a CocoaPods workflow.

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
   ```
   https://github.com/rbrovko/YYModel-SPM.git
   ```
3. Select version **1.0.4** (or **Up to Next Major**).
4. Add **YYModel** to your target.

### Package.swift

```swift
dependencies: [
    .package(url: "https://github.com/rbrovko/YYModel-SPM.git", from: "1.0.4")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            .product(name: "YYModel", package: "YYModel-SPM")
        ]
    )
]
```

---

## Usage

```objc
// Objective-C
#import <YYModel/YYModel.h>

@interface User : NSObject
@property (nonatomic, copy) NSString *name;
@property (nonatomic, assign) NSInteger age;
@end

NSDictionary *json = @{ @"name": @"Alice", @"age": @30 };
User *user = [User yy_modelWithDictionary:json];
```

```swift
// Swift — import the module and call ObjC API
import YYModel

let json: [String: Any] = ["name": "Alice", "age": 30]
let user = User.yy_model(with: json)
```

---

## Versioning

This wrapper follows YYModel's own version tags. The source files vendored here are fetched verbatim from:

```
https://github.com/ibireme/YYModel.git  tag: 1.0.4
```

To update to a new YYModel release, re-run `create_yymodel_spm.sh` with the new version and push a matching git tag.

---

## License

YYModel is released under the **MIT License**. See [LICENSE](https://github.com/ibireme/YYModel/blob/master/LICENSE) in the original repository.
