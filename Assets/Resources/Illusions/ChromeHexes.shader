Shader "Illusions/synthwave/ChromeHexes"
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
                float2 q = p * 3.2 + float2(0.0, t * 0.15);
                float2 h = hexcell(q);
                float2 id = q - h;
                float d = hexdist(h);
                float w = 0.5 + 0.5 * sin(id.x * 0.9 + id.y * 1.3 - t * 0.9);
                float bev = smoothstep(0.02, 0.2, 0.5 - d * 0.5774);
                float sh = 0.5 + 0.5 * sin(h.y * 4.0 + w * 3.0);
                float3 c = lerp(float3(0.1, 0.02, 0.25), lerp(float3(0.95, 0.25, 0.75), float3(0.3, 0.95, 1.0), sh), 0.25 + 0.75 * w) * bev;
                return c + float3(1.0, 1.0, 1.0) * pow(sh, 14.0) * 0.5 * bev;
            }

            KI_FRAG
            ENDCG
        }
    }
}
