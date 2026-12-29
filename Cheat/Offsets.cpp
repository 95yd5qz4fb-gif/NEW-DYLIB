// Offsets.mm
#include "patch.h"
#include "Offsets.hpp"

uintptr_t Offsets::get_main = 0;
uintptr_t Offsets::get_transform = 0;
uintptr_t Offsets::get_transformNode = 0;
uintptr_t Offsets::WorldToViewpoint = 0;
uintptr_t Offsets::get_position = 0;
uintptr_t Offsets::Team = 0;
uintptr_t Offsets::Local = 0;
uintptr_t Offsets::get_HP = 0;
uintptr_t Offsets::get_maxHP = 0;
uintptr_t Offsets::get_IsDieing = 0;
uintptr_t Offsets::get_IsVisible = 0;
uintptr_t Offsets::GetLocalPlayer = 0;
uintptr_t Offsets::CurrentMatch = 0;
uintptr_t Offsets::Camera_main = 0;
uintptr_t Offsets::GetRotation = 0;
uintptr_t Offsets::get_isLocalTeam = 0;
uintptr_t Offsets::get_IsSighting = 0;
uintptr_t Offsets::get_IsFiring = 0;
uintptr_t Offsets::WorldToScreenPoint = 0;
uintptr_t Offsets::GetHeadPositions = 0;
uintptr_t Offsets::Component_GetTransform = 0;
uintptr_t Offsets::GetForward = 0;
uintptr_t Offsets::Player_GetHeadCollider = 0;
uintptr_t Offsets::Transform_GetPosition = 0;
uintptr_t Offsets::GetAnimator = 0;
uintptr_t Offsets::Physics_Raycast = 0;
uintptr_t Offsets::set_aim = 0;
uintptr_t Offsets::HipPosition = 0;
uintptr_t Offsets::LeftShoulderPosition = 0;
uintptr_t Offsets::RightShoulderPosition = 0;
uintptr_t Offsets::LeftAnklePosition = 0;
uintptr_t Offsets::RightAnklePosition = 0;
uintptr_t Offsets::LeftToePosition = 0;
uintptr_t Offsets::RightToePosition = 0;
uintptr_t Offsets::LeftHandPosition = 0;
uintptr_t Offsets::RightHandPosition = 0;
uintptr_t Offsets::RightForeArmPosition = 0;
uintptr_t Offsets::LeftForeArmPosition = 0;
uintptr_t Offsets::CameraMain = 0;
uintptr_t Offsets::IsClientBot = 0;
uintptr_t Offsets::IsAvatarInit = 0;
uintptr_t Offsets::MatchPlayers = 0;
uintptr_t Offsets::Transform_INTERNAL_SetPosition = 0;
uintptr_t Offsets::get_IsWalking = 0;
uintptr_t Offsets::get_IsCrouching = 0;
uintptr_t Offsets::get_InPhysicFreeze = 0;
uintptr_t Offsets::IsInVehicle = 0;
uintptr_t Offsets::LocalPlayerID = 0;
uintptr_t Offsets::TracePlayerID = 0;
uintptr_t Offsets::LocalPlayer = 0;
uintptr_t Offsets::LocalObserver = 0;
uintptr_t Offsets::LocalSpectator = 0;
uintptr_t Offsets::ObserverIsInited = 0;
uintptr_t Offsets::SpectatorIsInited = 0;
uintptr_t Offsets::IsObserverTarget = 0;
uintptr_t Offsets::IsPendingRevive = 0;

uintptr_t Offsets::IsFiringPlayer = 0;
uintptr_t Offsets::GetWeaponOnHand = 0;
uintptr_t Offsets::Alloc = 0;
uintptr_t Offsets::AllocCopyFrom = 0;
uintptr_t Offsets::GetItemDataID = 0;
uintptr_t Offsets::GetDamage = 0;
uintptr_t Offsets::GetplayerID = 0;
uintptr_t Offsets::TransformNode = 0;
uintptr_t Offsets::get_gameObject = 0;
uintptr_t Offsets::get_HeadCollider = 0;
uintptr_t Offsets::get_sharedMaterial = 0;
uintptr_t Offsets::GenerateCheckParams = 0;
uintptr_t Offsets::GetAimingAttackableEntity = 0;
uintptr_t Offsets::Player_TakeDamage = 0;
uintptr_t Offsets::GameFacade_Send = 0;
uintptr_t Offsets::PlayerID_op_Implicit = 0;
uintptr_t Offsets::CurrentGameSimulationTimer = 0;
uintptr_t Offsets::GetCheckData = 0;
uintptr_t Offsets::PackVector3Pos = 0;
uintptr_t Offsets::get_CurHP = 0;
uintptr_t Offsets::DPPPFBHIHJA = 0;
uintptr_t Offsets::get_realtimeSinceStartup = 0;

uintptr_t Offsets::Class_RUDP_CHANGE_INVENTORY_ON_HAND_c = 0;
uintptr_t Offsets::ChangeInventoryOnHand = 0;

uintptr_t Offsets::Class_message_StartFiring_c = 0;
uintptr_t Offsets::Player_StartFiring_Internal = 0;

uintptr_t Offsets::Message_Common_Ctor = 0;

uintptr_t Offsets::List_Add_Float = 0;
uintptr_t Offsets::List_Add_RuntimeType = 0;
uintptr_t Offsets::List_Clear_Float = 0;
uintptr_t Offsets::List_Clear_RuntimeType = 0;

uintptr_t Offsets::Weapon_GetScatterNum = 0;
uintptr_t Offsets::Weapon_InitWarmup = 0;
uintptr_t Offsets::DamageMessage_Ctor = 0;
uintptr_t Offsets::StopFire = 0;

uintptr_t Offsets::Player_AimQuaternion = 0;
uintptr_t Offsets::Player_AimCounter = 0;

uintptr_t Offsets::Match_State = 0;
uintptr_t Offsets::HeadPosition = 0;
uintptr_t Offsets::Weapon_CheckParams = 0;

uintptr_t Offsets::LocalPlayer_PlayerAttributes  = 0;
uintptr_t Offsets::PlayerAttributes_DamageModule = 0;

uintptr_t Offsets::GetHipTF              = 0;
uintptr_t Offsets::Weapon_GetType        = 0;
uintptr_t Offsets::LocalPlayer_PlayerID2 = 0;
uintptr_t Offsets::IsFalling = 0;
uintptr_t Offsets::get_CurrentLocalPlayer = 0;
uintptr_t Offsets::Transform_INTERNAL_GetPosition = 0;

uintptr_t Offsets::ResetSwapWeaponTime = 0;
uintptr_t Offsets::GuestManager = 0;
uintptr_t Offsets::ResetGuest = 0;
uintptr_t Offsets::APICCTMove = 0;
uintptr_t Offsets::IsMoving = 0;
uintptr_t Offsets::IsParachuting = 0;
uintptr_t Offsets::IsInVehicleFunc = 0;
uintptr_t Offsets::IsAvatarReadyFunc = 0;
uintptr_t Offsets::IsClientBotField = 0;
uintptr_t Offsets::HipTFFunc = 0;
// Offsets for Free Fire (UnityFramework-relative, same values as the old Sh4ko build)
void initOffsets(void) {
    Offsets::get_main                        = 0x8D444B8; // Camera get_camera
    Offsets::get_transform                   = 0x8D9AA20; // Component_GetTransform
    Offsets::WorldToViewpoint                = 0x8D43E38;
    Offsets::get_position                    = 0x8DA9F3C; // Transform get_position
    Offsets::Team                            = 0x5B3D6FC; // get_isLocalTeam
    Offsets::Local                           = 0x5B15AF4; // get name
    Offsets::get_HP                          = 0x5B93E38; // GetHp
    Offsets::get_maxHP                       = 0x5AF5B4C; // get_MaxHP
    Offsets::get_IsDieing                    = 0x5B03378;
    Offsets::get_IsVisible                   = 0x5B21214; // get_isVisible
    Offsets::GetLocalPlayer                  = 0x34CE240;
    Offsets::CurrentMatch                    = 0x5DB7F50; // Curent_Match
    Offsets::Camera_main                     = 0x8D444B8; // get_camera
    Offsets::GetRotation                     = 0; // not in reference SDK; GetRotation() uses GetForward
    Offsets::get_isLocalTeam                 = 0x5B3D6FC;
    Offsets::get_IsSighting                  = 0x5B0F4BC;
    Offsets::get_IsFiring                    = 0x5B05490;
    Offsets::WorldToScreenPoint              = 0; // not in reference SDK, unused
    Offsets::GetHeadPositions                = 0x5BB5D34;
    Offsets::Component_GetTransform          = 0x8D9AA20;
    Offsets::GetForward                      = 0x8DAA85C;
    Offsets::Player_GetHeadCollider          = 0x5B1A3A8;
    Offsets::Transform_GetPosition           = 0x8DA9FA0; // Transform_INTERNAL_GetPosition
    Offsets::Physics_Raycast                 = 0x696008C;
    Offsets::set_aim                         = 0x5B1C3E0;
    Offsets::get_gameObject                  = 0; // not in reference SDK, unused
    Offsets::get_HeadCollider                = 0x5B1A3A8;
    Offsets::MatchPlayers                    = 0x148;
    Offsets::Transform_INTERNAL_SetPosition  = 0x8DAA078;
    Offsets::Transform_INTERNAL_GetPosition  = 0x8DA9FA0;
    Offsets::IsFalling                       = 0; // not in reference SDK, unused
    Offsets::get_CurrentLocalPlayer          = 0x34CE240;
    Offsets::GetWeaponOnHand                 = 0; // not in reference SDK, unused
    Offsets::get_IsWalking                   = 0;
    Offsets::get_IsCrouching                 = 0;
    Offsets::get_InPhysicFreeze              = 0;
    Offsets::IsInVehicle                     = 0;
    Offsets::IsClientBot                     = 0;
    Offsets::IsAvatarInit                    = 0;

    // OB56 port offsets
    Offsets::ResetSwapWeaponTime             = 0x5B1C25C;
    Offsets::GuestManager                    = 0x7333464;
    Offsets::ResetGuest                      = 0x7334E68;
    Offsets::APICCTMove                      = 0x5B1137C;
    Offsets::IsMoving                        = 0x5B0F004;
    Offsets::IsParachuting                   = 0x5B033D8;
    Offsets::IsInVehicleFunc                 = 0x5B03640;
    Offsets::IsAvatarReadyFunc               = 0x5B1683C;
    Offsets::IsClientBotField                = 0x518;
    Offsets::HipTFFunc                       = 0x5BB5EE4;
}
