local mod = get_mod("gbbh")
local modData = {
    name = mod:localize("mod_name"),
    description = mod:localize("mod_description"),
    is_togglable = true,
    allow_rehooking = true,

    options = {
        widgets = {
            {
                setting_id = "group_ping",
                type = "group",
                sub_widgets = {
                    {
                        setting_id = "ping_enabled",
                        type = "checkbox",
                        default_value = true,
                    },
                    {
                        setting_id = "ping_owner_priority",
                        type = "checkbox",
                        default_value = true,
                    },
                    {
                        setting_id = "ping_ignore_arbitrators",
                        type = "checkbox",
                        default_value = true,
                    }
                }
            },
            {
                setting_id = "group_rescue",
                type = "group",
                sub_widgets = {
                    {
                        setting_id = "rescue_enabled",
                        type = "checkbox",
                        default_value = true,
                    },
                    {
                        setting_id = "rescue_owner_priority",
                        type = "checkbox",
                        default_value = true,
                    }
                }
            },
            {
                setting_id = "group_scouting",
                type = "group",
                sub_widgets = {
                    {
                        setting_id = "scouting_enabled",
                        type = "checkbox",
                        default_value = true,
                    }
                }
            }
        }
    }
}

local Enum = mod:io_dofile("gbbh/scripts/mods/gbbh/data/enum")

mod.UnitPriority = {
    ["renegade_netgunner"] = Enum.Priority.High,
    ["chaos_poxwalker_bomber"] = Enum.Priority.High,
    ["chaos_hound"] = Enum.Priority.High,
    ["chaos_hound_mutator"] = Enum.Priority.High,

    ["renegade_sniper"] = Enum.Priority.Medium,
    ["renegade_grenadier"] = Enum.Priority.Medium,
    ["cultist_grenadier"] = Enum.Priority.Medium,

    ["chaos_plague_ogryn_sprayer"] = Enum.Priority.Low,
    ["cultist_flamer"] = Enum.Priority.Low,
    ["renegade_flamer"] = Enum.Priority.Low
}

mod._DEBUG = false

return modData
