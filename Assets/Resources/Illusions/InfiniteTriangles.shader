Shader "Illusions/sacred/InfiniteTriangles"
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
                float z = frac(t * 0.09);
                float2 q = p * pow(2.0, 1.0 - z);
                float v = 0.0;
                float s = 1.0;
                float a0 = 0.0;
                for (int i = 0; i < 7; i++) {
                    float d = max(abs(q.x) * 0.866 + q.y * 0.5, -q.y) - 0.5;
                    float k = float(i) + z;
                    float e = smoothstep(0.02, 0.0, abs(d) / s) ;
                    float w = smoothstep(0.0, 1.0, k) * smoothstep(7.0, 5.5, k);
                    v += e * w;
                    a0 += e * w * k;
                    q = -q * 2.0;
                    s *= 2.0;
                }
                float3 b = 0.5 * hue(length(p) * 0.3 + t * 0.03) * exp(-length(p));
                return b * 0.6 + hue(a0 * 0.13 + 0.55) * v;
            }

            KI_FRAG
            ENDCG
        }
    }
}
