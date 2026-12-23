Shader "Illusions/fractals/EmberShip"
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
                float2 c0 = float2(-1.7615, -0.028) + float2(p.x, -p.y) * 0.05;
                float2 z = float2(0.0, 0.0);
                float n = 0.0;
                float m = 0.0;
                for (int i = 0; i < 44; i++) {
                    z = abs(z);
                    z = float2(z.x * z.x - z.y * z.y, 2.0 * z.x * z.y) + c0;
                    m = dot(z, z);
                    if (m > 64.0) break;
                    n += 1.0;
                }
                float s = (n - log2(max(log2(max(m, 1.001)), 0.001)) + 2.0) / 30.0;
                s = sat(s);
                return n > 43.0 ? float3(0.0, 0.0, 0.0) : float3(pow(s, 0.8) * 1.5, pow(s, 1.9) * 1.25, pow(s, 4.5)) * (0.92 + 0.08 * sin(t * 0.5 + s * 6.0));
            }

            KI_FRAG
            ENDCG
        }
    }
}
