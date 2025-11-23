local M = {} -- Create a local table to hold the module's functions and data

function M.SkillUse(skillName)
    return Skills.Use(skillName)
end

function M.ValueGet(skillName)
    return Skills.GetValue(skillName)
end

return M