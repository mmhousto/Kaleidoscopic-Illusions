Shader "Illusions/op_art/TumblingBlocks"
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
                float2 q = rot(p, 0.12 * sin(t * 0.3)) * (3.4 + 0.6 * sin(t * 0.23));
                float2 h = hexcell(q);
                float a = atan2(h.y, h.x) + 0.5236 + 1.0472;
                float k = floor(modp(a, 6.28318) / 2.0944);
                float inv = 0.5 + 0.5 * sin(t * 0.4);
                float shade = k < 0.5 ? 0.12 : (k < 1.5 ? 0.5 : 0.95);
                float alt = k < 0.5 ? 0.95 : (k < 1.5 ? 0.5 : 0.12);
                float v = lerp(shade, alt, inv);
                return lerp(float3(0.06, 0.05, 0.12), float3(0.98, 0.9, 0.72), v);
            }

            KI_FRAG
            ENDCG
        }
    }
}
