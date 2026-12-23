Shader "Illusions/sacred/GoldenSpiral"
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
                float3 c = float3(0.03, 0.02, 0.07);
                float an = 2.399963 + 0.0016 * sin(t * 0.13);
                for (int i = 1; i < 130; i++) {
                    float k = float(i);
                    float r = 0.105 * sqrt(k);
                    float a = k * an + t * 0.1;
                    float2 d = p - r * float2(cos(a), sin(a));
                    float s = 0.018 + 0.016 * sin(k * 0.12 - t * 1.1) + 0.012 * r;
                    c = lerp(c, hue(k * 0.006 + 0.08 - t * 0.02), smoothstep(s + 0.007, s - 0.004, length(d)));
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
