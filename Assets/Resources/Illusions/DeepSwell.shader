Shader "Illusions/ocean/DeepSwell"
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
                float3 c = lerp(float3(1.0, 0.55, 0.4), float3(0.25, 0.2, 0.5), sat(p.y));
                for (int i = 0; i < 11; i++) {
                    float k = float(i);
                    float y = 0.55 - k * 0.15 + (0.05 + 0.008 * k) * sin(p.x * (4.2 - 0.2 * k) + t * (0.35 + 0.05 * k) + k * 1.9) + 0.02 * sin(p.x * 9.0 - t * 0.6 + k);
                    float d = p.y - y;
                    float3 h = lerp(float3(0.35, 0.65, 0.8), float3(0.01, 0.07, 0.2), k / 10.0);
                    c = lerp(c, h + 0.3 * smoothstep(0.035, 0.0, abs(d)), smoothstep(0.004, -0.004, d));
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
