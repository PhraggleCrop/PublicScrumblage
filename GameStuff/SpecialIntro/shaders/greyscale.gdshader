shader_type canvas_item;

// Allows you to blend between colored (0.0) and monochrome (1.0)
uniform float saturation : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    vec4 tex_color = texture(TEXTURE, UV);
    
    // Standard luminosity weights for human perception of RGB
    float grayscale = dot(tex_color.rgb, vec3(0.299, 0.587, 0.114));
    
    // Mix between the original color and the monochrome value
    COLOR.rgb = mix(vec3(grayscale), tex_color.rgb, saturation);
    COLOR.a = tex_color.a; // Keep original transparency
}
