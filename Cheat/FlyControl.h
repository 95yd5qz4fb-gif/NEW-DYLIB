#pragma once
#include <cmath>
// Fly step math from Monite OB56. Units: meters, seconds, meters per second. Y is up.
namespace FlyControl {

struct Vec3 { float x, y, z; };

constexpr float kMinSpeed = 1.0f;
constexpr float kMaxSpeed = 30.0f;
constexpr float kMaxVerticalSpeed = 8.0f;
constexpr float kGravity = 9.81f;
constexpr float kMinDt = 1.0f / 240.0f;
constexpr float kMaxDt = 1.0f / 20.0f;
constexpr float kMaxCoord = 1.0e6f;

inline bool IsFinite(float v) { return std::isfinite(v); }

inline bool IsValidPoint(Vec3 v) {
    return IsFinite(v.x) && IsFinite(v.y) && IsFinite(v.z) &&
           std::fabs(v.x) < kMaxCoord && std::fabs(v.y) < kMaxCoord && std::fabs(v.z) < kMaxCoord;
}

inline float Clamp(float v, float lo, float hi) {
    return v < lo ? lo : (v > hi ? hi : v);
}

struct Input {
    Vec3 playerPos;
    Vec3 facing;
    float targetAltitude;
    bool moving;
    float speed;
    float dt;
};

inline Vec3 ComputeStep(const Input& in) {
    Vec3 out{0.0f, 0.0f, 0.0f};
    if (!IsValidPoint(in.playerPos) || !IsValidPoint(in.facing) || !IsFinite(in.targetAltitude) ||
        !IsFinite(in.speed) || !IsFinite(in.dt)) {
        return out;
    }
    const float dt = Clamp(in.dt, kMinDt, kMaxDt);
    const float speed = Clamp(in.speed, kMinSpeed, kMaxSpeed);

    if (in.moving) {
        const float len = std::sqrt(in.facing.x * in.facing.x + in.facing.z * in.facing.z);
        if (len > 1e-4f) {
            out.x = in.facing.x / len * speed * dt;
            out.z = in.facing.z / len * speed * dt;
        }
    }

    const float maxStep = kMaxVerticalSpeed * dt;
    const float err = in.targetAltitude - in.playerPos.y;
    out.y = Clamp(err, -maxStep, maxStep) + kGravity * dt * dt;
    return out;
}

}  // namespace FlyControl
