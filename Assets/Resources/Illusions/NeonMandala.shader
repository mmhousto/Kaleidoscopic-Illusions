Shader "Illusions/neon/NeonMandala"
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
                float r = length(p);
                float2 q = kaleido(p, 8.0, t * 0.1);
                float g = 0.0;
                for (int i = 1; i < 5; i++) {
                    float k = float(i);
                    g += 0.012 / (abs(length(q - float2(0.24 * k, 0.0)) - 0.13 - 0.05 * sin(t * 0.7 + k)) + 0.006);
                }
                return tone(hue(r * 0.5 - t * 0.06) * g * 0.75);
            }

            KI_FRAG
            ENDCG
        }
    }
}
