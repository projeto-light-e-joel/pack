#version 150

#moj_import <fog.glsl>
uniform mat4 ModelViewMat;
uniform mat4 ProjMat;
uniform int FogShape;


in vec3 Position;
in vec4 Color;
in vec2 UV0;
in ivec2 UV2;

uniform sampler2D Sampler2;

out float vertexDistance;
out vec4 vertexColor;
out vec2 texCoord0;

#moj_import <pt_hud.glsl>

void main() {
    vec4 tint = Color;
    gl_Position = ProjMat * ModelViewMat * vec4(ptHud(Position, tint), 1.0);

    vertexDistance = fog_distance(Position, FogShape);
    vertexColor = tint * texelFetch(Sampler2, UV2 / 16, 0);
    texCoord0 = UV0;
}
