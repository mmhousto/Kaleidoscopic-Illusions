using System;
using TMPro;
using UnityEngine;
using UnityEngine.UI;

namespace KI
{
    /// <summary>Small helpers for building the interface in code.</summary>
    static class Ui
    {
        public static readonly Color Background = new Color32(0x0B, 0x08, 0x18, 0xFF);
        public static readonly Color Card = new Color32(0x1A, 0x14, 0x33, 0xFF);
        public static readonly Color Button = new Color32(0x3A, 0x2E, 0x68, 0xFF);
        public static readonly Color Accent = new Color32(0xD8, 0x1B, 0x7E, 0xFF);
        public static readonly Color Text = Color.white;
        public static readonly Color Dim = new Color32(0xC3, 0xBC, 0xE0, 0xFF);

        static Sprite rounded;

        static Sprite Rounded
        {
            get
            {
                if (rounded != null) return rounded;
                const int size = 64;
                const float radius = size / 2f;
                var texture = new Texture2D(size, size, TextureFormat.RGBA32, false) { wrapMode = TextureWrapMode.Clamp };
                for (var y = 0; y < size; y++)
                    for (var x = 0; x < size; x++)
                    {
                        var d = Vector2.Distance(new Vector2(x + 0.5f, y + 0.5f), new Vector2(radius, radius));
                        texture.SetPixel(x, y, new Color(1, 1, 1, Mathf.Clamp01(radius - d)));
                    }
                texture.Apply();
                rounded = Sprite.Create(texture, new Rect(0, 0, size, size), Vector2.one / 2, 100, 0,
                    SpriteMeshType.FullRect, Vector4.one * (radius - 1));
                return rounded;
            }
        }

        public static RectTransform Rect(string name, Transform parent)
        {
            var rect = new GameObject(name, typeof(RectTransform)).GetComponent<RectTransform>();
            rect.SetParent(parent, false);
            return rect;
        }

        public static RectTransform Stretch(this RectTransform rect, float left = 0, float bottom = 0, float right = 0, float top = 0)
        {
            rect.anchorMin = Vector2.zero;
            rect.anchorMax = Vector2.one;
            rect.offsetMin = new Vector2(left, bottom);
            rect.offsetMax = new Vector2(-right, -top);
            return rect;
        }

        public static RectTransform Panel(string name, Transform parent, Color color, bool roundCorners = true)
        {
            var rect = Rect(name, parent);
            var image = rect.gameObject.AddComponent<Image>();
            image.color = color;
            if (roundCorners)
            {
                image.sprite = Rounded;
                image.type = Image.Type.Sliced;
                image.pixelsPerUnitMultiplier = 1f;
            }
            return rect;
        }

        public static TextMeshProUGUI Label(string text, Transform parent, float size, Color color,
            TextAlignmentOptions align = TextAlignmentOptions.Left, bool bold = false)
        {
            var label = Rect("Label", parent).gameObject.AddComponent<TextMeshProUGUI>();
            label.text = text;
            label.fontSize = size;
            label.color = color;
            label.alignment = align;
            label.fontStyle = bold ? FontStyles.Bold : FontStyles.Normal;
            label.raycastTarget = false;
            return label;
        }

        public static Button TextButton(string name, string text, Transform parent, Color color, Action onClick, float height = 104)
        {
            var rect = Panel(name, parent, color);
            var button = rect.gameObject.AddComponent<Button>();
            var colors = button.colors;
            colors.disabledColor = new Color(1, 1, 1, 0.45f);
            button.colors = colors;
            button.onClick.AddListener(() => onClick());
            var label = Label(text, rect, 36, Text, TextAlignmentOptions.Center, true);
            label.rectTransform.Stretch(20, 4, 20, 4);
            label.enableAutoSizing = true;
            label.fontSizeMin = 22;
            label.fontSizeMax = 36;
            var element = rect.gameObject.AddComponent<LayoutElement>();
            element.preferredHeight = height;
            element.minHeight = height;
            element.flexibleWidth = 1;
            return button;
        }

        public static void SetText(this Button button, string text)
        {
            var label = button.GetComponentInChildren<TextMeshProUGUI>(true);
            if (label.text != text) label.text = text;
        }

        public static VerticalLayoutGroup Column(this RectTransform rect, float spacing, int padding)
        {
            var group = rect.gameObject.AddComponent<VerticalLayoutGroup>();
            group.spacing = spacing;
            group.padding = new RectOffset(padding, padding, padding, padding);
            group.childControlWidth = group.childControlHeight = true;
            group.childForceExpandWidth = true;
            group.childForceExpandHeight = false;
            return group;
        }

        public static RectTransform Row(string name, Transform parent, float spacing = 20)
        {
            var rect = Rect(name, parent);
            var group = rect.gameObject.AddComponent<HorizontalLayoutGroup>();
            group.spacing = spacing;
            group.childControlWidth = group.childControlHeight = true;
            group.childForceExpandWidth = group.childForceExpandHeight = true;
            return rect;
        }
    }
}
