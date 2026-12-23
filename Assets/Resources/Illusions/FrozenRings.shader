Shader "Illusions/frost/FrozenRings"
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
                float a = atan2(p.y, p.x);
                float c6 = cos(modp(a + t * 0.05, 1.0472) - 0.5236);
                float h = r * c6 / 0.866;
                float d = lerp(r, h, 0.5 + 0.5 * sin(t * 0.3));
                float x = sin(d * 26.0 - t * 0.9);
                float f = vnoise(p * 9.0);
                float3 c = lerp(float3(0.03, 0.15, 0.35), float3(0.8, 0.95, 1.0), smoothstep(-0.5, 0.9, x + 0.5 * f - 0.25));
                return c * (0.75 + 0.25 * c6);
            }

            KI_FRAG
            ENDCG
        }
    }
}
