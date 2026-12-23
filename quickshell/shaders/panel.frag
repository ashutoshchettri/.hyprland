#version 440
// Background of an attached DropPanel: a box that melts into the edges it hangs from.
// Rebuild after editing: /usr/lib/qt6/bin/qsb --qt6 -o panel.frag.qsb panel.frag

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float fillet;   // radius of the joint with an edge
    vec2 size;      // of this item
    vec4 box;       // the panel: x, y, width, height
    vec2 corners;   // bottom-left, bottom-right radius
    vec4 edges;     // 1 where attached: left, top, right, bottom
    vec4 color;     // premultiplied
};

void main() {
    vec2 p = qt_TexCoord0 * size;

    vec2 half_ = box.zw * 0.5;
    vec2 q = p - box.xy - half_;
    float r = q.y > 0.0 ? (q.x < 0.0 ? corners.x : corners.y) : 0.0;
    vec2 c = abs(q) - half_ + r;
    float panel = min(max(c.x, c.y), 0.0) + length(max(c, 0.0)) - r;

    // Distance to each attached edge; the others are pushed far away.
    vec4 d = mix(vec4(1e5), vec4(p, size - p), edges);
    float edge = min(min(d.x, d.y), min(d.z, d.w));

    // Union with a circular joint, the same curve as the frame's corners.
    float shape = max(fillet, min(panel, edge)) - length(max(fillet - vec2(panel, edge), 0.0));
    // The edges themselves are drawn by the bar and frame, outside this item.
    fragColor = color * clamp(0.5 - shape, 0.0, 1.0) * qt_Opacity;
}
