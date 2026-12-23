Shader "Illusions/first_sight/ColorTunnel"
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
                float r = max(length(p), 0.001);
                float a = atan2(p.y, p.x) / 6.28318;
                float z = 0.6 / r + t * 0.45;
                float tw = a * 12.0 + sin(z * 0.6);
                float ck = aas(sin(z * 6.28318) * sin(tw * 6.28318 * 0.5), 0.12);
                return lerp(hue(z * 0.08), hue(z * 0.08 + 0.45) * 0.25, ck) * smoothstep(0.03, 0.55, r);
            }

            KI_FRAG
            ENDCG
        }
    }
}
