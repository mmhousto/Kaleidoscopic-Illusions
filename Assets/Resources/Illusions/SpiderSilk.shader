Shader "Illusions/haunted/SpiderSilk"
{
    Properties
    {
        [HideInInspector] _MainTex ("Unused", 2D) = "white" {}
        _T ("Time", Float) = 0
        _Size ("Output size", Vector) = (9, 16, 0, 0)
    }
    SubShader
    {
        Cull Off ZWrite Off ZTest Always
        Pass
        {
            CGPROGRAM
            #pragma target 3.5
            #pragma vertex KIVert
            #pragma fragment KIFrag
            #include "../../Shaders/KICommon.cginc"

            float3 illusion(float2 p, float t)
            {
                float a = atan2(p.y, p.x) + 0.05 * sin(t * 0.4);
                float r = length(p) * (1.0 + 0.04 * sin(t * 0.7 + a * 2.0));
                float s = 0.5236;
                float k = modp(a, s) / s;
                float sag = 1.0 + 0.42 * k * (1.0 - k) * 2.0;
                float ring = log(r * sag + 0.02) * 4.2 - t * 0.12;
                float w = abs(frac(ring) - 0.5) * (r + 0.02) * 0.25;
                float ray = min(k, 1.0 - k) * s * r;
                float3 c = lerp(float3(0.22, 0.12, 0.4), float3(0.02, 0.02, 0.08), sat(length(p - float2(0.35, 0.8))));
                c = lerp(c, float3(0.98, 0.93, 0.75), smoothstep(0.42, 0.41, length(p - float2(0.35, 0.8))));
                float g = glow(w) * 0.55 + glow(ray) * 0.45;
                float dew = smoothstep(0.75, 1.0, vnoise(float2(ring * 3.0, a * 14.0)));
                return tone(c + float3(0.75, 0.8, 1.0) * g * (0.7 + dew));
            }

            KI_FRAG
            ENDCG
        }
    }
}
