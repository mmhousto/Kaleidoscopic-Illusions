Shader "Illusions/sacred/FlowerOfLife"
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
                float2 q = rot(p, t * 0.05) * (2.1 + 0.35 * sin(t * 0.25));
                float g = 0.0;
                float2 h = hexcell(q);
                for (int i = 0; i < 7; i++) {
                    float a = float(i) * 1.0472 + 0.5236;
                    float2 o = i == 6 ? float2(0.0, 0.0) : float2(cos(a), sin(a));
                    g += 0.014 / (abs(length(h - o) - 1.0) + 0.012);
                }
                return tone(lerp(float3(1.0, 0.75, 0.3), float3(0.5, 0.35, 1.0), 0.5 + 0.5 * sin(length(p) * 4.0 - t * 0.6)) * g * 0.8);
            }

            KI_FRAG
            ENDCG
        }
    }
}
