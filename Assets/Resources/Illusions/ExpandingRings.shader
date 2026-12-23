Shader "Illusions/first_sight/ExpandingRings"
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
                float x = r * 7.0 - t * 0.7 + 0.35 * sin(a * 6.0 + t * 0.4) * smoothstep(0.0, 0.6, r);
                return lerp(float3(0.04, 0.03, 0.12), hue(r * 0.35 - t * 0.04), aas(sin(x * 6.28318), 0.35));
            }

            KI_FRAG
            ENDCG
        }
    }
}
