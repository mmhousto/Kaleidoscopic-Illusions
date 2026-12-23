Shader "Illusions/fractals/NewtonBasins"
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
                float2 z = rot(p, 0.2 * sin(t * 0.1)) * 1.3;
                float a = 1.0 + 0.32 * sin(t * 0.17);
                float n = 0.0;
                for (int i = 0; i < 24; i++) {
                    float2 z2 = float2(z.x * z.x - z.y * z.y, 2.0 * z.x * z.y);
                    float2 z3 = float2(z2.x * z.x - z2.y * z.y, z2.x * z.y + z2.y * z.x) - float2(1.0, 0.0);
                    float2 dd = 3.0 * z2;
                    float2 w = float2(z3.x * dd.x + z3.y * dd.y, z3.y * dd.x - z3.x * dd.y) / (dot(dd, dd) + 0.00001);
                    z -= a * w;
                    if (dot(w, w) < 0.0001) break;
                    n += 1.0;
                }
                float h = floor((atan2(z.y, z.x) + 3.4) / 2.0944) / 3.0;
                return hue(h + 0.12 + t * 0.012) * (0.25 + 0.75 * exp(-n * 0.13));
            }

            KI_FRAG
            ENDCG
        }
    }
}
