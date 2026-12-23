Shader "Illusions/space/OrbitRings"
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
                float3 c = stars(p * 9.0, t);
                for (int i = 0; i < 6; i++) {
                    float k = float(i);
                    float2 q = rot(p, k * 0.52 + t * 0.05);
                    q.y *= 2.3 + 0.8 * sin(t * 0.2 + k);
                    float R = 0.35 + 0.17 * k;
                    float d = abs(length(q) - R);
                    float a = t * (0.9 - 0.11 * k) + k * 2.0;
                    float3 h = hue(k * 0.13 + 0.55);
                    c += h * 0.004 / (d + 0.005);
                    float2 m = q - R * float2(cos(a), sin(a));
                    m.y /= 2.3;
                    c += h * 0.0035 / (dot(m, m) + 0.0012) * 0.6;
                }
                return tone(c + float3(1.0, 0.8, 0.45) * 0.012 / (dot(p, p) + 0.008));
            }

            KI_FRAG
            ENDCG
        }
    }
}
