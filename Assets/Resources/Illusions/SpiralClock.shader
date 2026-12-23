Shader "Illusions/clockwork/SpiralClock"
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
                float a = atan2(p.x, p.y);
                float turn = a / 6.28318;
                float l = log(r + 0.001) / 0.75 - turn - t * 0.06;
                float k = floor(l);
                float v = frac(l);
                float ang = turn * 12.0;
                float hr = frac(ang + 0.5) - 0.5;
                float mi = abs(frac(turn * 60.0 + 0.5) - 0.5);
                float3 c = lerp(float3(0.96, 0.9, 0.76), float3(0.82, 0.7, 0.5), v);
                c = lerp(float3(0.12, 0.07, 0.05), c, smoothstep(0.0, 0.03, min(v, 1.0 - v) - 0.03));
                c = lerp(c, float3(0.75, 0.5, 0.2), smoothstep(0.02, 0.0, abs(v - 0.08) - 0.015));
                c = lerp(c, float3(0.12, 0.06, 0.04), smoothstep(0.06, 0.03, abs(hr)) * smoothstep(0.02, 0.0, abs(v - 0.62) - 0.2));
                c = lerp(c, float3(0.2, 0.1, 0.06), smoothstep(0.12, 0.06, mi) * smoothstep(0.02, 0.0, abs(v - 0.2) - 0.05));
                return c * smoothstep(0.0, 0.14, r);
            }

            KI_FRAG
            ENDCG
        }
    }
}
