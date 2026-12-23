Shader "Illusions/op_art/ZebraVortex"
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
                float a = atan2(p.y, p.x) + 1.8 * sin(r * 3.0 - t * 0.5);
                float s = sin(a * 14.0 + 1.5 * sin(r * 12.0 - t * 0.8));
                return mono(aas(s, 0.08 + 0.05 / (r + 0.04)) * smoothstep(0.02, 0.07, r));
            }

            KI_FRAG
            ENDCG
        }
    }
}
