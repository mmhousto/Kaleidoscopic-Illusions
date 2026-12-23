Shader "Illusions/garden/PetalStorm"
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
                float3 c = float3(0.13, 0.03, 0.12);
                float r = length(p);
                float a = atan2(p.y, p.x);
                for (int i = 0; i < 11; i++) {
                    float k = float(i);
                    float R = 1.7 * pow(0.79, k);
                    float b = a + k * 0.42 + t * 0.07 * (modp(k, 2.0) * 2.0 - 1.0);
                    float e = R * (0.72 + 0.28 * abs(cos(b * 4.0)));
                    float d = r - e;
                    float3 h = lerp(float3(0.98, 0.42, 0.6), float3(1.0, 0.86, 0.6), k / 10.0);
                    c = lerp(c, h * (0.45 + 0.6 * sat(r / e)) , smoothstep(0.006, -0.006, d));
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
