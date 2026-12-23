Shader "Illusions/haunted/WatchingEyes"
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
                float2 q = p * 2.2;
                q.x += 0.5 * modp(floor(q.y), 2.0);
                float2 id = floor(q);
                float2 f = (frac(q) - 0.5) * 2.0;
                float h = hash(id);
                float blink = smoothstep(0.0, 0.25, abs(modp(t * 0.35 + h * 5.0, 5.0) - 2.5));
                float lid = 0.05 + 0.5 * blink;
                float2 look = 0.24 * float2(sin(t * 0.45 + 0.6 * h), 0.5 * cos(t * 0.33 + 0.6 * h));
                float shape = abs(f.y) - lid * sat(1.0 - f.x * f.x * 1.35);
                float3 c = lerp(float3(0.07, 0.02, 0.12), float3(0.16, 0.05, 0.22), 0.5 + 0.5 * sin(length(f) * 22.0));
                float3 e = float3(0.93, 0.9, 0.82) * (1.05 - 0.45 * abs(f.x));
                float d = length(f - look);
                float a = atan2(f.y - look.y, f.x - look.x);
                e = lerp(e, hue(h * 0.5 + 0.02) * (0.65 + 0.35 * sin(a * 16.0)), smoothstep(0.4, 0.37, d));
                e = lerp(e, float3(0.02, 0.0, 0.03), smoothstep(0.17, 0.15, length((f - look) * float2(1.8, 0.75))));
                e = lerp(e, float3(1.0, 1.0, 1.0), smoothstep(0.07, 0.05, length(f - look - float2(0.1, 0.13))));
                return lerp(c, e, smoothstep(0.02, -0.02, shape));
            }

            KI_FRAG
            ENDCG
        }
    }
}
