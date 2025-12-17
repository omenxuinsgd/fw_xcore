--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n=(loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/getDateData 就会执行到getDateDataaction
function getDateDataaction(url,context)
	table = JSON:decode(context)
	i18n.setLocale(table.lang)
	if(table.way == 'day' and table.alarm == nil) then
		result = dealSql(0)
	elseif(table.way == 'week' and table.alarm == nil) then
		result = dealSql(6)
	elseif(table.way == 'month' and table.alarm == nil) then 
		result = dealSql(29)
	else
		types = type(table.way)
		if(types == 'number') then
			result = dealSql(table.way)
		else
			sql = string.format("select * from Alertcap where target <> 'origin' and time between datetime('now','start of day', '0 days') and datetime('now','localtime');")
			result = cpp.sql_select(sql)
		end
		
	end
	return result
end

local function countByRule(data, ruleMappings)
    local counts = {
        safe = 0,
        alertCar = 0,
        alertHuman = 0,
        behavior = 0,
        enviroment = 0,
        unknown = 0
    }
    
    if not data or #data == 0 then
        return counts
    end

    for _, item in ipairs(data) do
        local rule = item.rule
        local total = tonumber(item.total) or 0
        
        for category, rules in pairs(ruleMappings) do
            if i18n.contains(rules, rule) then
                counts[category] = counts[category] + total
                break
            end
        end
    end
    
    return counts
end

-- 规则映射表，便于维护和扩展
local RULE_MAPPINGS = {
    safe = {"人员违规", "Human Safe"},
    behavior = {"异常行为", "Human Action"},
    enviroment = {"异常环境", "Things Safe"},
    alertHuman = {"周界人", "Human Alert"},
    alertCar = {"周界车", "Vehicle Alert"},
    unknown = {"未知", "Unknown"}
}


function dealSql(day)
	local sql = string.format("select count(*) as total,rule from Alertcap where target <> 'origin' and time between datetime('now','start of day','-%d days') and  datetime('now','localtime') group by rule", day)
	local res = cpp.sql_select(sql)
	local result = JSON:decode(res)
	if(result["count"] == 0) then
		return i18n.response(200, i18n.t('Suc'))
	else
		counts = countByRule(result["data"], RULE_MAPPINGS)
		counts["meta"] = "metatable"
	end
	return i18n.response(200, i18n.t('Suc'), counts, 6)
end