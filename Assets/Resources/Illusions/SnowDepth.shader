Shader "Illusions/frost/SnowDepth"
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
                float3 c = lerp(float3(0.35, 0.45, 0.65), float3(0.06, 0.1, 0.25), sat(p.y * 0.5 + 0.5));
                for (int i = 0; i < 8; i++) {
                    float k = float(i);
                    float s = 9.0 - k;
                    float2 q = p * s + float2(0.6 * sin(t * 0.2 + k) + k * 3.1, t * (0.45 + 0.12 * k));
                    float2 id = floor(q);
                    float h = hash(id + k * 13.0);
                    float2 f = frac(q) - 0.5 - 0.28 * float2(sin(h * 40.0), cos(h * 60.0));
                    c = lerp(c, float3(1.0, 1.0, 1.0), smoothstep(0.02 + 0.13 * h, 0.0, length(f)) * (0.4 + 0.07 * k));
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
