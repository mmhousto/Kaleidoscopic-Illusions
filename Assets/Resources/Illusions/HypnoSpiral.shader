Shader "Illusions/first_sight/HypnoSpiral"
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
                float s = sin(a * 3.0 + log(r + 0.02) * 9.0 - t * 1.6);
                float3 c = lerp(float3(0.02, 0.02, 0.05), float3(0.98, 0.95, 0.88), aas(s, 0.06 + 0.02 / (r + 0.05)));
                return c * smoothstep(0.0, 0.12, r);
            }

            KI_FRAG
            ENDCG
        }
    }
}
