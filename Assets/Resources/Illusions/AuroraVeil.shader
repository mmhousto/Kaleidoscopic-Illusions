Shader "Illusions/frost/AuroraVeil"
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
                float3 c = lerp(float3(0.02, 0.05, 0.14), float3(0.01, 0.01, 0.06), sat(p.y)) + stars(p * 8.0, t);
                for (int i = 0; i < 4; i++) {
                    float k = float(i);
                    float x = p.x * (0.9 + 0.2 * k);
                    float y = -0.25 + 0.2 * k + 0.22 * sin(x * 2.1 + t * 0.2 + k * 1.7) + 0.1 * vnoise(float2(x * 3.0 + k * 9.0, t * 0.2));
                    float d = p.y - y;
                    float ray = 0.45 + 0.55 * vnoise(float2(x * 16.0 + k * 5.0, t * 0.3));
                    c += lerp(float3(0.1, 1.0, 0.55), float3(0.6, 0.25, 1.0), sat(d * 1.4)) * ray * exp(-max(d, 0.0) * 3.2) * smoothstep(-0.05, 0.03, d) * 0.55;
                }
                float hill = -0.72 + 0.12 * vnoise(float2(p.x * 2.5, 1.0)) + 0.03 * vnoise(float2(p.x * 15.0, 2.0));
                return lerp(tone(c), float3(0.0, 0.01, 0.03), smoothstep(0.005, -0.005, p.y - hill));
            }

            KI_FRAG
            ENDCG
        }
    }
}
