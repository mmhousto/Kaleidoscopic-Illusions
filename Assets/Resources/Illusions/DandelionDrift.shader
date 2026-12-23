Shader "Illusions/garden/DandelionDrift"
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
                float3 c = lerp(float3(0.95, 0.72, 0.5), float3(0.35, 0.55, 0.75), sat(p.y * 0.5 + 0.5));
                for (int i = 0; i < 6; i++) {
                    float k = float(i);
                    float2 o = float2(modp(k * 0.83 + t * 0.05 * (1.0 + 0.2 * k), 3.6) - 1.8, 0.75 * sin(k * 2.3 + t * 0.18));
                    float s = 0.24 + 0.09 * sin(k * 3.1);
                    float2 q = rot(p - o, t * 0.12 + k);
                    float r = length(q) / s;
                    float a = atan2(q.y, q.x);
                    float sp = pow(0.5 + 0.5 * cos(a * 26.0), 5.0);
                    float m = smoothstep(1.0, 0.92, r) * (0.75 * sp * smoothstep(0.1, 0.9, r) + 0.65 * smoothstep(0.8, 0.98, r));
                    c = lerp(c, float3(1.0, 0.99, 0.95), sat(m));
                    c = lerp(c, float3(0.45, 0.3, 0.15), smoothstep(0.16, 0.12, r));
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
