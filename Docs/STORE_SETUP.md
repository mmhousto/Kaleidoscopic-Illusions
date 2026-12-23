# Store and ads setup

## 1. In-app purchases (17)

All are **Non-Consumable**. Use the same product IDs in App Store Connect and Play Console.
Each product has two files in `Store`, named after the end of its ID:

- `Store/Images/<name>.png` (1024 x 1024) is the product's promotional image.
- `Store/ReviewScreenshots/<name>.jpg` (2796 x 1290) is its App Review screenshot. The `StoreReviewScreenshots` test makes these again after a change to the menu.

A season pass is a one-time purchase that never expires, so it is not a subscription.
An ID can never be changed or reused once created, so copy and paste it.
Use the display name as the reference name too.

| Product ID | Display name | Description | US price |
|---|---|---|---|
| `com.morganhouston.kaleidoscopicillusions.pack.opart` | Op Art Pack | Six black-and-white motion illusions | $1.99 |
| `com.morganhouston.kaleidoscopicillusions.pack.neon` | Neon Kaleidoscope Pack | Six glowing neon illusions | $1.99 |
| `com.morganhouston.kaleidoscopicillusions.pack.deepspace` | Deep Space Pack | Six illusions from outer space | $1.99 |
| `com.morganhouston.kaleidoscopicillusions.pack.ocean` | Ocean Trance Pack | Six calm underwater illusions | $1.99 |
| `com.morganhouston.kaleidoscopicillusions.pack.sacred` | Sacred Geometry Pack | Six geometric pattern illusions | $1.99 |
| `com.morganhouston.kaleidoscopicillusions.pack.fractals` | Infinite Fractals Pack | Six endless fractal illusions | $1.99 |
| `com.morganhouston.kaleidoscopicillusions.pack.stills` | Moving Stills Pack | Six still images that seem to move | $1.99 |
| `com.morganhouston.kaleidoscopicillusions.pack.synthwave` | Synthwave Pack | Six retro 80s-style illusions | $1.99 |
| `com.morganhouston.kaleidoscopicillusions.pack.garden` | Garden Bloom Pack | Six flower and nature illusions | $1.99 |
| `com.morganhouston.kaleidoscopicillusions.pack.frost` | Winter Frost Pack | Six snow and ice illusions | $1.99 |
| `com.morganhouston.kaleidoscopicillusions.pack.haunted` | Haunted Halls Pack | Six spooky illusions | $1.99 |
| `com.morganhouston.kaleidoscopicillusions.pack.candy` | Candy Pop Pack | Six sweet, colorful illusions | $1.99 |
| `com.morganhouston.kaleidoscopicillusions.pack.clockwork` | Clockwork Pack | Six brass and clockwork illusions | $1.99 |
| `com.morganhouston.kaleidoscopicillusions.pack.jewels` | Jewel Box Pack | Six sparkling gemstone illusions | $1.99 |
| `com.morganhouston.kaleidoscopicillusions.season1` | Season 1 Pass | All 14 Season 1 packs, yours to keep | $9.99 |
| `com.morganhouston.kaleidoscopicillusions.removeads` | Remove Ads | No banners and no ads between illusions | $2.99 |
| `com.morganhouston.kaleidoscopicillusions.season1.ultimate` | Season 1 Ultimate | All 14 Season 1 packs, plus no ads | $11.99 |

**App Store Connect:** open your app > Monetization > In-App Purchases > +.
For each product:

1. Choose Non-Consumable, then enter the reference name and product ID.
2. Set the price and availability.
3. Add an English localization with the display name and description above.
4. Add a review screenshot. Use one picture of the unlock sheet for the packs, and one of Settings for Remove Ads.
5. Leave Family Sharing off unless you want it. It cannot be turned off again.

Before testing:

- Confirm the app's bundle ID in App Store Connect is `com.MorganHouston.KaleidoscopicIllusions`. I assumed it matches Android. If it differs, change it in Player Settings.
- Sign the Paid Apps agreement and complete the banking and tax forms. Without them no product loads, even in sandbox.
- The first in-app purchases must be submitted together with an app version.

**Play Console:** Monetize with Play > Products > One-time products. Add the same IDs, then activate each one. Upload a build to internal testing first, or prices will not load.

## 2. Ads (Unity LevelPlay)

Ads are off until these are filled in. The app never gives a free reward when ads are off.

1. In the LevelPlay dashboard, add the iOS and Android apps.
2. For each app, create a Rewarded, an Interstitial and a Banner ad unit.
3. In Unity, open `Assets/Resources/MonetizationConfig` and paste the app keys and ad unit IDs. They are public identifiers, not secrets.
4. Open the project in the Unity Editor. The core LevelPlay SDK is already listed in `Assets/LevelPlay/Editor`. In Ads Mediation > Network Manager, install the ad networks you want, starting with Unity Ads, then commit the files it adds.
5. Android: let External Dependency Manager enable its Gradle templates when it asks, then choose Assets > External Dependency Manager > Android Resolver > Resolve. iOS: it generates the Podfile when you build, so CocoaPods must be installed on the Mac.
6. Add the `app-ads.txt` lines LevelPlay gives you to your developer website.

If you show personalized ads in the EEA, UK or Switzerland, Google and some other networks need a certified consent platform (CMP). The app's own question covers LevelPlay's consent setting, but it is not a certified CMP. Add one before turning those networks on there.

## 3. Also needed before release

- **Privacy policy:** publish one and put its https address in `MonetizationConfig`. Both stores require it.
- **Google Play public key:** copy it from Play Console > Monetization setup into `MonetizationConfig`. It turns on receipt checks on Android.
- **App privacy forms:** declare device identifiers and advertising data in App Store Connect and in Play's Data safety form, and answer yes to Play's advertising ID question.
- **Audience:** the app is set up for a general audience. If you aim it at children, tick `childDirected` in `MonetizationConfig`, which turns off personalized ads, and follow each store's rules for kids' apps.
- **Upload key:** `Keys/uploadKey.keystore` is in this public repository. Ask Google for an upload key reset (Play Console > App integrity), and keep the new key out of the repository. Deleting the file is not enough, because it stays in the history.
- **Version:** set to 2.0, build 2. Raise the build number if you have already uploaded a higher one.

## Releasing another season

1. Add the shaders to `Assets/Resources/Illusions`. Copy an existing one and keep the flash-safety rule in `Assets/Shaders/KICommon.cginc`.
2. Copy `Assets/Scripts/Core/Season1.cs` to `Season2.cs`, change the number and fill in its `Paid(...)` packs.
3. Add `Season2()` to `DefineSeasons` in `CatalogData.cs`. The menu, prices and offers follow from that, and the newest season is shown first.
4. Add rows to the table above for each pack, `season2` and `season2.ultimate`. Create the same products in both stores.
5. Raise the app version and submit the update together with the new products.

A pass covers its own season only, so Season 1 owners can buy Season 2. An Ultimate removes ads for good, and later seasons then offer that player only the plain pass. Do not add packs to a season after release unless you want its pass owners to get them free.

The tests check that every shader compiles, shows a picture and does not flash.
