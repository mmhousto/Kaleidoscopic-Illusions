Shader "Illusions/clockwork/PendulumWave"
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
                float3 c = lerp(float3(0.13, 0.08, 0.07), float3(0.05, 0.03, 0.05), sat(p.y * 0.4 + 0.5));
                for (int i = 0; i < 15; i++) {
                    float k = float(i);
                    float y = 1.35 - 0.19 * k;
                    float an = 0.72 * sin(t * (0.75 + 0.035 * k));
                    float2 o = float2(an, y);
                    float d = length(p - o);
                    float3 b = lerp(float3(1.0, 0.8, 0.35), float3(0.9, 0.35, 0.2), k / 14.0);
                    c = lerp(c, b * 0.35, smoothstep(0.006, 0.002, abs(p.y - y)) * 0.6);
                    c = lerp(c, b * 0.3, smoothstep(0.14, 0.05, d) * 0.6);
                    c = lerp(c, b * (1.15 - 4.5 * length(p - o - float2(-0.025, 0.03))) , smoothstep(0.084, 0.078, d));
                    c += 0.6 * smoothstep(0.03, 0.01, length(p - o - float2(-0.028, 0.032)));
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
