using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Text;
using UnityEngine;

namespace XSDK.Auth
{
    [Serializable]
    public class SocialButton
    {
        public string id;
        public string title;
        public string iconSystemName; // iOS SF Symbol name
        public string iconAssetName;  // iOS asset catalog name
        public string androidIcon;    // Android drawable resource name
    }

    public static class AuthOverlayBridge
    {
#if UNITY_IOS && !UNITY_EDITOR
        [DllImport("__Internal")]
        private static extern void UnityAuthOverlay_Show(string json);

        [DllImport("__Internal")]
        private static extern void UnityAuthOverlay_UpdateSocialButtons(string json);

        [DllImport("__Internal")]
        private static extern void UnityAuthOverlay_Dismiss();
#endif

        private const string AndroidPluginClass = "com.example.unityauth.AuthOverlay";

        public static void Show(IList<SocialButton> socialButtons = null)
        {
            string payload = BuildJson(socialButtons);
            if (string.IsNullOrEmpty(payload))
            {
                payload = null;
            }
#if UNITY_ANDROID && !UNITY_EDITOR
            using (var unityPlayer = new AndroidJavaClass("com.unity3d.player.UnityPlayer"))
            using (var activity = unityPlayer.GetStatic<AndroidJavaObject>("currentActivity"))
            using (var plugin = new AndroidJavaClass(AndroidPluginClass))
            {
                plugin.CallStatic("show", activity, payload);
            }
#elif UNITY_IOS && !UNITY_EDITOR
            UnityAuthOverlay_Show(payload);
#else
            Debug.Log($"[AuthOverlayBridge] Show overlay with payload: {payload}");
#endif
        }

        public static void UpdateSocialButtons(IList<SocialButton> socialButtons)
        {
            string payload = BuildJson(socialButtons);
            if (string.IsNullOrEmpty(payload))
            {
                payload = null;
            }
#if UNITY_ANDROID && !UNITY_EDITOR
            using (var unityPlayer = new AndroidJavaClass("com.unity3d.player.UnityPlayer"))
            using (var activity = unityPlayer.GetStatic<AndroidJavaObject>("currentActivity"))
            using (var plugin = new AndroidJavaClass(AndroidPluginClass))
            {
                plugin.CallStatic("updateSocialButtons", activity, payload);
            }
#elif UNITY_IOS && !UNITY_EDITOR
            UnityAuthOverlay_UpdateSocialButtons(payload);
#else
            Debug.Log($"[AuthOverlayBridge] Update social buttons with payload: {payload}");
#endif
        }

        public static void Dismiss()
        {
#if UNITY_ANDROID && !UNITY_EDITOR
            using (var unityPlayer = new AndroidJavaClass("com.unity3d.player.UnityPlayer"))
            using (var activity = unityPlayer.GetStatic<AndroidJavaObject>("currentActivity"))
            using (var plugin = new AndroidJavaClass(AndroidPluginClass))
            {
                plugin.CallStatic("dismiss", activity);
            }
#elif UNITY_IOS && !UNITY_EDITOR
            UnityAuthOverlay_Dismiss();
#else
            Debug.Log("[AuthOverlayBridge] Dismiss overlay");
#endif
        }

        private static string BuildJson(IList<SocialButton> socialButtons)
        {
            if (socialButtons == null || socialButtons.Count == 0)
            {
                return string.Empty;
            }

            var builder = new StringBuilder();
            builder.Append('[');
            bool firstButton = true;
            foreach (var button in socialButtons)
            {
                if (button == null || string.IsNullOrEmpty(button.id))
                {
                    continue;
                }

                if (!firstButton)
                {
                    builder.Append(',');
                }
                firstButton = false;

                var fields = new List<string>
                {
                    JsonPair("id", button.id)
                };

                if (!string.IsNullOrEmpty(button.title))
                {
                    fields.Add(JsonPair("title", button.title));
                }
                if (!string.IsNullOrEmpty(button.iconSystemName))
                {
                    fields.Add(JsonPair("iconSystemName", button.iconSystemName));
                }
                if (!string.IsNullOrEmpty(button.iconAssetName))
                {
                    fields.Add(JsonPair("iconAssetName", button.iconAssetName));
                }
                if (!string.IsNullOrEmpty(button.androidIcon))
                {
                    fields.Add(JsonPair("icon", button.androidIcon));
                }

                builder.Append('{');
                for (int i = 0; i < fields.Count; i++)
                {
                    if (i > 0)
                    {
                        builder.Append(',');
                    }
                    builder.Append(fields[i]);
                }
                builder.Append('}');
            }
            builder.Append(']');
            return firstButton ? string.Empty : builder.ToString();
        }

        private static string JsonPair(string key, string value)
        {
            return string.Concat('"', key, '"', ':', '"', Escape(value), '"');
        }

        private static string Escape(string value)
        {
            return value.Replace("\\", "\\\\").Replace("\"", "\\\"");
        }
    }
}
