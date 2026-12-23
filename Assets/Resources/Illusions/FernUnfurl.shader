Shader "Illusions/garden/FernUnfurl"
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
                float2 q = p;
                float3 c = lerp(float3(0.02, 0.1, 0.07), float3(0.04, 0.2, 0.12), sat(p.y * 0.5 + 0.5));
                for (int i = 0; i < 7; i++) {
                    float k = float(i);
                    float side = modp(k, 2.0) * 2.0 - 1.0;
                    float2 o = float2((q.x - side * 0.42) * side, q.y - (1.45 - 0.48 * k));
                    float rr = length(o);
                    float a = atan2(o.y, o.x);
                    float s = frac((a + (4.2 + 0.45 * sin(t * 0.4 + k)) * log(rr + 0.03) + k * 0.7) / 6.28318);
                    float w = smoothstep(0.24, 0.12, abs(s - 0.5));
                    float leaf = 0.6 + 0.4 * sin(a * 26.0 + rr * 20.0);
                    c = lerp(c, lerp(float3(0.12, 0.5, 0.2), float3(0.72, 0.95, 0.35), leaf) * (1.1 - 0.5 * rr), w * smoothstep(0.52, 0.47, rr));
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
