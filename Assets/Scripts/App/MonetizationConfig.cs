using UnityEngine;

namespace KI
{
    /// <summary>
    /// Store and ad settings, edited in Assets/Resources/MonetizationConfig.
    /// These values ship inside the app, so none of them may be a secret.
    /// </summary>
    public sealed class MonetizationConfig : ScriptableObject
    {
        [System.Serializable]
        public sealed class AdKeys
        {
            public string appKey = "";
            public string rewardedUnit = "";
            public string interstitialUnit = "";
            public string bannerUnit = "";
            [Tooltip("The LevelPlay placement every ad is reported under. It must match the dashboard exactly.")]
            public string placement = "Game_Screen";
        }

        [Header("LevelPlay dashboard. Ads stay off while the app key is empty.")]
        public AdKeys android = new AdKeys();
        public AdKeys ios = new AdKeys();

        [Header("True if the app is aimed at children: no personalized ads, no tracking prompt.")]
        public bool childDirected;

        [Header("Play Console > Monetization setup > Licensing (base64). Enables receipt checks.")]
        [TextArea] public string googlePlayPublicKey = "";

        public string privacyPolicyUrl = "";

        public AdKeys ForThisPlatform =>
            Application.platform == RuntimePlatform.IPhonePlayer ? ios : android;

        public static MonetizationConfig Load()
        {
            var config = Resources.Load<MonetizationConfig>("MonetizationConfig");
            return config != null ? config : CreateInstance<MonetizationConfig>();
        }
    }
}
