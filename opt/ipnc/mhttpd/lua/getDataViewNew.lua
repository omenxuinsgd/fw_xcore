--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n=(loadfile "lua/I18n.lua")()
function getDataViewNewaction(url,context)
	jsontable = JSON:decode(context) or {}
	local lang = jsontable.lang or 'zh-cn'
	i18n.setLocale(lang)
	local day = jsontable.way or 1
	if(jsontable.way == 'day') then
		day = 0
	elseif(jsontable.way == 'week') then
		day = 6
	elseif(jsontable.way == 'month') then
		day = 29
	elseif(jsontable.way == 'quarter') then
		day = 44
	else
		if(type(jsontable.way) == 'number') then
			day = jsontable.way - 1
		end
	end
		local result = cpp.sql_select("select regCache,capCache from ParamsSet where id = 1")
		local dj = JSON:decode(result)["data"]
		local regCache = tonumber(dj[1]["regCache"])
		local capCache = tonumber(dj[1]["capCache"])
		local mo = cpp.sql_select("select count(*) as modelNum from AlarmType where belong in (3,4,5,6)")
		local mj = JSON:decode(mo)["data"]
		local modelCount = tonumber(mj[1]["modelNum"]) or 0
		
		local data = {}
		if(jsontable.way == 'all') then
			data = dealAllData()
		else
			data = dealTimeData(day)
		end
		data["regCache"] = regCache
		data["capCache"] = capCache
		data["modelCount"] = modelCount
   --返回必须是字符串
   return I18n.response(200, I18n.t('Suc'),data)
end

local dynamicList = {"Alertcap", "Facecap", "Human", "Vehicle", "Cycle", "CarNo", "FaceRecord", "VehicleRecord", "Medical"}
local constantList = {"Place", "Persons", "Car"}
local medicalField = {"parkinson","heart_rate", "cerebra_infarction", "express","bloodoxygen","temperature","bloodpressure"}
-- 规则映射表，便于维护和扩展
local Rule_Mapping = {
	 safe = {"人员违规", "Human Safe"},
	 behavior = {"异常行为", "Human Action"},
	 enviroment = {"异常环境", "Things Safe"},
	 alertHuman = {"周界人", "Human Alert"},
	 alertCar = {"周界车", "Vehicle Alert"},
	 unknown = {"未知", "Unknown"}
}
	
function dealAllData()
	local merge = {}
	for i=1,#dynamicList do
		table.insert(merge, i, dynamicList[i])
	end
	for i=1,#constantList do
		table.insert(merge, constantList[i])
	end
	local result = {}
	for i=1, #merge do
		local res = dealSql('constant',merge[i])
		result[res["key"]] = res["total"]
		-- table.insert(result, res)
	end
	for i=1, #medicalField do
		local res = dealSql('constant','Medical', {field="type", value=medicalField[i], key=medicalField[i]})
		-- table.insert(result, res)
		result[res["key"]] = res["total"]
	end
	for category, rules in pairs(Rule_Mapping) do
	  local res = dealSql('constant','Alertcap', {field="rule", value=rules, key=category})
	  -- table.insert(result, res)
		result[res["key"]] = res["total"]
	end
	return result
end

function dealTimeData(day)
	local result = {}
	for i= 1,#constantList do
		local res = dealSql('constant',constantList[i])
		-- table.insert(result,res)
		result[res["key"]] = res["total"]
	end
	for i= 1, #dynamicList do
		local res = dealSql('dynamic',dynamicList[i], day)
		-- table.insert(result, res)
		result[res["key"]] = res["total"]
	end
	
	for i=1, #medicalField do
			local res = dealSql('dynamic','Medical', {field="type", value=medicalField[i], key=medicalField[i], day=day})
			-- table.insert(result, res)
			result[res["key"]] = res["total"]
		end
		for category, rules in pairs(Rule_Mapping) do
		  local res = dealSql('dynamic','Alertcap', {field="rule", value=rules, key=category, day=day})
		  -- table.insert(result, res)
			result[res["key"]] = res["total"]
		end
		
	return result
end

function dealSql(way,tab,day)
	local sql = ''
	local key = ''
	if(way == 'dynamic') then
		if(type(day) == 'table') then
			key = string.lower(day["key"]) .. "Count"
			if(type(day["value"]) == 'string') then
				sql = string.format("select count(*) as total from %s where %s = \'%s\'", tab, day["field"], day["value"])
			elseif(type(day["value"] == "table")) then
				local str = table.concat(day["value"], ',')
				str = string.gsub(str, ',',"','")
				local where = "where "..day["field"].." in ('"..str.."')"
				sql = string.format("select count(*) as total from %s %s", tab, where)
			end
		else
			key = string.lower(tab) .. "Count"
			sql = string.format("select count(*) as total from %s where time between datetime('now', 'start of day','-%d days') and datetime('now', 'start of day','+1 days', '-1 seconds')", tab, day)
		end
	else
		if(day == nil) then
			sql = string.format("select count(*) as total from %s", tab)
			key = string.lower(tab) .. "Count"
		else
			key = string.lower(day["key"]) .. "Count"
			if(type(day["value"]) == 'string') then
				sql = string.format("select count(*) as total from %s where %s = \'%s\'", tab, day["field"], day["value"])
			elseif(type(day["value"] == "table")) then
				local str = table.concat(day["value"], ',')
				str = string.gsub(str, ',',"','")
				local where = "where "..day["field"].." in ('"..str.."')"
				sql = string.format("select count(*) as total from %s %s", tab, where)
			end
		end
	end
	local result = cpp.sql_select(sql)
	local dd = JSON:decode(result)["data"]
	local total = 0
	if(dd ~= nil) then
		total = tonumber(dd[1]["total"])
	end
	return {
		sql=sql,
		total=total,
		key=key
	}
end