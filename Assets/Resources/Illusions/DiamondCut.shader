Shader "Illusions/jewels/DiamondCut"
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
                float2 q = kaleido(p, 8.0, t * 0.05);
                float r = q.x;
                float3 c = float3(0.02, 0.03, 0.08);
                float v = 0.0;
                float2 a = q;
                float e = 1.0;
                for (int i = 0; i < 5; i++) {
                    float an = 0.35 + 0.42 * float(i);
                    float2 n = float2(cos(an), sin(an));
                    float d = dot(a, n) - 0.36 + 0.03 * float(i);
                    e = min(e, abs(d));
                    if (d > 0.0) {
                        a = a - 2.0 * d * n;
                        v += 1.0 + float(i) * 0.6;
                    }
                    a.y = abs(a.y);
                }
                float l = 0.5 + 0.5 * sin(v * 2.1 + a.x * 5.0 + a.y * 3.0 + t * 0.22);
                c = lerp(float3(0.1, 0.25, 0.5), float3(0.92, 0.98, 1.0), l * l);
                c += 0.35 * hue(a.x * 1.5 + v * 0.17 + t * 0.03) * (1.0 - l);
                c += 0.35 * smoothstep(0.012, 0.0, e);
                return lerp(c, c * 0.35, smoothstep(0.9, 1.5, length(p)));
            }

            KI_FRAG
            ENDCG
        }
    }
}
