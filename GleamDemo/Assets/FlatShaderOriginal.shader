Shader "Custom/FlatShaderOriginal" {
	Properties {
      _ColorShadow ("Shadow", Color) = (0.0, 0.0, 0.0, 1.0)
      _ColorLight ("Light", Color) = (0.0, 0.0, 0.0, 1.0)
      _ColorIgnore ("Ignore", Color) = (1.0, 0.0, 1.0, 1.0)
      _ColorThreeshold ("Threeshold", Range(0.0,1.0)) = 0.8
      _SpecThreeshold ("Spec Threeshold", Range(0.0,1.0)) = 0.8
      _SpecWidth ("Spec Width", Range(0.0,1.0)) = 0.95
      _BumpMap ("Bumpmap", 2D) = "bump" {}
    }
	SubShader {
		Tags { "RenderType"="Opaque" }
		
		CGPROGRAM
		#pragma surface surf BlinnPhong3 noambient addshadow fullforwardshadows
		
		struct Input {
			float4 color: COLOR;
			float2 uv_MainTex;
        	float2 uv_BumpMap;
		};
		
		fixed4 _ColorShadow;
		fixed4 _ColorLight;
		fixed4 _ColorIgnore;
		fixed _ColorThreeshold;
		fixed _SpecThreeshold;
		fixed _SpecWidth;
		sampler2D _BumpMap;
		
		half4 LightingBlinnPhong3 (SurfaceOutput s, fixed3 lightDir, half3 viewDir, fixed atten)
		{
			fixed4 c;
			
			#ifdef SPOT
			fixed mult = 1.2;
			#else
			fixed mult = atten * 5;
			#endif
			
			#ifdef DIRECTIONAL
			bool r = true;
			#else
			bool r = false;
			#endif
			
			fixed diff = max(0.0, dot(s.Normal, lightDir)) * mult;
			
			if (atten > 0 && !r && (diff > _ColorThreeshold) ) {
				c.rgb = _LightColor0.rgb;
				
			} else {
				fixed angle = max(0.0, dot(s.Normal, viewDir));
				if (atten > 0.1 && angle < _SpecThreeshold && angle > _SpecWidth ) {
					if (r) {
						c.rgb = _ColorLight.rgb;
					} else {
						c.rgb = _LightColor0.rgb;
					}
				}
				else {
					c.rgb = _ColorShadow.rgb;
				}
			}
			c.a = 1.0;
			return c;
		}
		
		void surf (Input IN, inout SurfaceOutput o) {
			o.Albedo = 0;
			o.Specular = 0.5;
			o.Gloss = 0.5;
			o.Normal = UnpackNormal (tex2D (_BumpMap, IN.uv_BumpMap));
		}

		ENDCG
	} 
	Fallback "Off"
}