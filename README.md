# amazon-login

An unofficial interface for the Amazon API. Not affiliated with or endorsed by Amazon.

Login with Amazon's token service: the three grants by region, and an access token kept fresh for a client of Amazon's APIs.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-interfaces/amazon-login", branch: "main")`
- `.product(name: "Amazon Login", package: "amazon-login")`
- `.product(name: "Amazon Login HTTP Client", package: "amazon-login")`, which needs `traits: ["HTTPClient"]` on the `.package` line
- `.product(name: "Amazon Login Test Support", package: "amazon-login")`
- `.product(name: "Amazon Login Selling Partner Failure", package: "amazon-login")`, which needs `traits: ["SellingPartner"]` on the `.package` line

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `HTTP` here has the same name as the one of Zewo/zewo, and no alias is known to build both into one app.

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Amazon Login` (library)
- `Amazon Login HTTP Client` (library)
- `Amazon Login Test Support` (library)
- `Amazon Login Selling Partner Failure` (library)

## Traits

- `HTTPClient`
- `SellingPartner`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Amazon_Login

- `Amazon.Login` (struct)
- `Amazon.Login.Grant` (enum)
- `Amazon.Login.Region` (enum)

### Amazon_Login_Selling_Partner_Failure

- `` Amazon.`Selling Partner` `` (enum)
- `` Amazon.`Selling Partner`.Failure `` (enum)
- `` Amazon.`Selling Partner`.Failure.Reason `` (struct)
- `` Amazon.`Selling Partner`.Failure.Refusal `` (struct)
