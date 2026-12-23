Shader "Illusions/fractals/JuliaMorph"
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
                float2 z = rot(p, 0.3) * 1.25;
                float2 k = 0.7885 * float2(cos(t * 0.045 + 2.2), sin(t * 0.045 + 2.2));
                float n = 0.0;
                float m = 0.0;
                for (int i = 0; i < 48; i++) {
                    z = float2(z.x * z.x - z.y * z.y, 2.0 * z.x * z.y) + k;
                    m = dot(z, z);
                    if (m > 64.0) break;
                    n += 1.0;
                }
                float s = n - log2(max(log2(max(m, 1.001)), 0.001)) + 2.0;
                return n > 47.0 ? float3(0.02, 0.0, 0.06) : hue(0.6 + s * 0.028) * sat(s * 0.075);
            }

            KI_FRAG
            ENDCG
        }
    }
}
