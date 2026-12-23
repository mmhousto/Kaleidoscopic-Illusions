Shader "Illusions/clockwork/CopperMandala"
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
                float2 q = kaleido(p, 12.0, t * 0.05);
                float r = length(q);
                float3 c = float3(0.09, 0.05, 0.05);
                float h = 0.0;
                for (int i = 0; i < 6; i++) {
                    float k = float(i);
                    float R = 0.16 + 0.19 * k;
                    float w = 0.045 + 0.012 * sin(k * 2.0 + t * 0.5);
                    float2 d = rot(q, 0.2618 * modp(k, 2.0) * (q.y > 0.0 ? 0.0 : 0.0)) - float2(R, 0.0);
                    float ring = abs(length(d) - w) - 0.011;
                    float bar = max(abs(q.y - 0.17 * R) - 0.006, abs(q.x - R - 0.09) - 0.07);
                    float band = abs(r - R - 0.095 - 0.012 * cos(24.0 * atan2(q.y, q.x))) - 0.008;
                    float m = min(ring, min(bar, band));
                    h = max(h, smoothstep(0.006, -0.006, m) * (0.75 + 0.25 * sin(k * 1.7 + t * 0.4)));
                    h = max(h, 0.35 * smoothstep(w, w - 0.02, length(d)));
                }
                return lerp(c, lerp(float3(0.95, 0.55, 0.3), float3(1.0, 0.86, 0.5), 0.5 + 0.5 * sin(r * 9.0 - t * 0.6)), h);
            }

            KI_FRAG
            ENDCG
        }
    }
}
