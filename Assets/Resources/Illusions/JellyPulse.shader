Shader "Illusions/ocean/JellyPulse"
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
                float3 c = lerp(float3(0.0, 0.03, 0.12), float3(0.0, 0.12, 0.25), sat(p.y * 0.5 + 0.5));
                for (int i = 0; i < 5; i++) {
                    float k = float(i);
                    float2 o = float2(sin(k * 2.4) * 1.05 + 0.1 * sin(t * 0.3 + k), modp(k * 0.53 + t * 0.07, 2.8) - 1.4);
                    float2 q = (p - o) * (2.4 + 0.4 * sin(k));
                    float b = 1.0 + 0.14 * sin(t * 1.3 + k);
                    float3 h = hue(0.5 + 0.09 * k);
                    float d = length(float2(q.x / b, max(q.y, 0.0) * 1.25));
                    float bell = smoothstep(0.52, 0.48, d) * step(0.0, q.y);
                    c += h * bell * (0.15 + 0.85 * pow(d * 2.0, 4.0)) * 0.8;
                    float x = q.x + 0.07 * sin(q.y * 7.0 + t * 1.5 + k);
                    float te = pow(0.5 + 0.5 * cos(x * 26.0), 6.0) * step(q.y, 0.0) * smoothstep(-1.5, 0.0, q.y) * smoothstep(0.46, 0.4, abs(x));
                    c += h * te * 0.55;
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
