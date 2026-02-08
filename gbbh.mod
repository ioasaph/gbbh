return {
    run = function()
        fassert(rawget(_G, "new_mod"), "Failed to load Darktide Mod Framework.")

        new_mod("gbbh", {
            mod_script = "gbbh/scripts/mods/gbbh/gbbh",
            mod_data = "gbbh/scripts/mods/gbbh/gbbh_data",
            mod_localization = "gbbh/scripts/mods/gbbh/gbbh_localization",
        })
    end,
    packages = {},
}
