Shader "Illusions/neon/LaserLace"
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
                float2 q = kaleido(p, 10.0, t * 0.06);
                float g = 0.0;
                for (int i = 0; i < 5; i++) {
                    float k = float(i);
                    float2 w = rot(q - float2(0.2 + 0.2 * k, 0.0), 0.7 * k + t * 0.15);
                    g += 0.007 / (abs(w.y + 0.06 * sin(w.x * 8.0 + t)) + 0.005);
                }
                return tone(lerp(float3(1.0, 0.1, 0.6), float3(0.1, 0.8, 1.0), 0.5 + 0.5 * sin(length(p) * 6.0 - t * 0.7)) * g);
            }

            KI_FRAG
            ENDCG
        }
    }
}
