Shader "Illusions/ocean/Whirlpool"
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
                float a = atan2(p.y, p.x) + 2.2 / (r + 0.25) + t * 0.35;
                float n = vnoise(float2(cos(a), sin(a)) * 3.0 + r * 5.0 - t * 0.3);
                float s = sin(a * 5.0 + r * 9.0 + n * 3.5);
                float3 c = lerp(float3(0.0, 0.1, 0.22), float3(0.1, 0.62, 0.72), 0.5 + 0.5 * s);
                c += float3(0.8, 0.95, 1.0) * pow(sat(s), 9.0) * 0.8;
                return c * smoothstep(0.02, 0.6, r);
            }

            KI_FRAG
            ENDCG
        }
    }
}
