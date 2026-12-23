Shader "Illusions/space/PulsarWaves"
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
                float v = 0.0;
                float x = p.x;
                float env = exp(-x * x * 4.5);
                for (int i = 0; i < 26; i++) {
                    float k = float(i);
                    float y0 = 0.86 - k * 0.07;
                    float h = env * 0.34 * pow(vnoise(float2(x * 7.0 + k * 3.7, k * 1.3 + t * 0.35)), 2.0) + 0.012 * vnoise(float2(x * 14.0, k + t * 0.4));
                    float d = p.y - (y0 + h);
                    v = d < 0.0 ? 0.0 : v;
                    v = max(v, smoothstep(0.011, 0.003, abs(d)));
                }
                return lerp(float3(0.01, 0.01, 0.03), lerp(float3(0.5, 0.75, 1.0), float3(1.0, 0.7, 0.95), 0.5 + 0.5 * p.y), v * smoothstep(1.35, 0.9, abs(x)));
            }

            KI_FRAG
            ENDCG
        }
    }
}
