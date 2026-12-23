using System;
using System.Collections.Generic;
using System.Security.Cryptography;
using System.Text;
using UnityEngine;

namespace KI
{
    public enum AdConsent { NotAsked, Personalized, Limited }

    [Serializable]
    public sealed class SaveData
    {
        [Serializable]
        public sealed class Rental
        {
            public string pack;
            public long untilTicks;
        }

        public List<string> owned = new List<string>();
        public List<Rental> rentals = new List<Rental>();
        public AdConsent adConsent = AdConsent.NotAsked;
        public bool warningAccepted;
        public bool gentleMotion;
    }

    /// <summary>
    /// Persists <see cref="SaveData"/> with a device-bound signature. This stops
    /// casual editing or copying of a save; it is not a defence against a
    /// modified app. The store stays the source of truth for purchases.
    /// </summary>
    public sealed class SaveFile
    {
        const string DataKey = "ki.save";
        const string SignatureKey = "ki.save.sig";

        readonly byte[] key;

        public SaveFile(string deviceId)
        {
            using (var sha = SHA256.Create())
                key = sha.ComputeHash(Encoding.UTF8.GetBytes("kaleidoscopic-illusions/save/v1/" + deviceId));
        }

        public SaveData Load()
        {
            var json = PlayerPrefs.GetString(DataKey, "");
            if (json.Length == 0) return new SaveData();

            SaveData data;
            try { data = JsonUtility.FromJson<SaveData>(json) ?? new SaveData(); }
            catch (ArgumentException) { return new SaveData(); }

            if (!Matches(Sign(json), PlayerPrefs.GetString(SignatureKey, "")))
            {
                // Keep harmless preferences, drop anything worth money.
                data.owned.Clear();
                data.rentals.Clear();
            }
            return data;
        }

        public void Save(SaveData data)
        {
            var json = JsonUtility.ToJson(data);
            PlayerPrefs.SetString(DataKey, json);
            PlayerPrefs.SetString(SignatureKey, Sign(json));
            PlayerPrefs.Save();
        }

        string Sign(string json)
        {
            using (var hmac = new HMACSHA256(key))
                return Convert.ToBase64String(hmac.ComputeHash(Encoding.UTF8.GetBytes(json)));
        }

        static bool Matches(string a, string b) =>
            CryptographicOperations.FixedTimeEquals(Encoding.UTF8.GetBytes(a), Encoding.UTF8.GetBytes(b));
    }
}
