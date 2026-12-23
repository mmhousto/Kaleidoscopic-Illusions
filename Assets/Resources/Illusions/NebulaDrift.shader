Shader "Illusions/space/NebulaDrift"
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
                float2 q = p * 1.5 + float2(t * 0.03, -t * 0.02);
                float a = fbm(q + fbm(q * 1.7 + t * 0.04) * 1.8);
                float b = fbm(q * 2.1 - a * 1.4 + 9.0);
                float3 c = lerp(float3(0.02, 0.01, 0.08), float3(0.75, 0.15, 0.55), smoothstep(0.25, 0.8, a));
                c = lerp(c, float3(0.15, 0.55, 0.95), smoothstep(0.4, 0.85, b) * 0.8);
                c *= 0.35 + 0.75 * smoothstep(0.2, 0.75, b);
                c += float3(1.0, 0.75, 0.45) * pow(sat(a * b * 1.6), 5.0);
                return c + stars(p * 9.0, t);
            }

            KI_FRAG
            ENDCG
        }
    }
}
