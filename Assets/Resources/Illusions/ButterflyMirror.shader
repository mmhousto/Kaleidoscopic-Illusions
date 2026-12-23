Shader "Illusions/garden/ButterflyMirror"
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
                float2 q = float2(abs(p.x), p.y);
                float fl = 0.82 + 0.16 * sin(t * 1.1);
                q.x /= fl;
                float a = atan2(q.y + 0.05, q.x);
                float r = length(q + float2(0.0, 0.05));
                float e = 0.62 + 0.33 * sin(a * 2.0 + 0.5) * sin(a * 2.0 + 0.5) + 0.22 * cos(a * 3.0 - 0.9);
                float d = r / max(e, 0.05);
                float n = sin(d * 17.0 + a * 4.0 + sin(a * 9.0));
                float3 c = lerp(float3(0.75, 0.9, 0.72), float3(0.95, 0.97, 0.85), sat(p.y * 0.5 + 0.5));
                float3 w = lerp(hue(0.55 + 0.35 * d + t * 0.02), float3(0.04, 0.02, 0.08), smoothstep(0.55, 0.75, n) + smoothstep(0.84, 0.9, d));
                w = lerp(w, float3(1.0, 0.95, 0.8), smoothstep(0.075, 0.06, length(q - float2(0.6, 0.38))));
                c = lerp(c, w, smoothstep(1.01, 0.99, d));
                return lerp(c, float3(0.08, 0.05, 0.08), smoothstep(0.045, 0.035, length(float2(p.x, max(abs(p.y + 0.02) - 0.33, 0.0)))));
            }

            KI_FRAG
            ENDCG
        }
    }
}
