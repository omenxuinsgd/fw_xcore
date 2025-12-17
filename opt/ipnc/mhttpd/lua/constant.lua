--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
moduleSql = (loadfile "lua/moduleSql.lua")()
ConstantParse = {model={}}

ConstantParse.model["zh-cn"] = {
	-- "抓拍",
	-- "未佩戴安全帽报警",
	-- "未佩戴口罩报警",
	-- "未穿戴工作服报警",
	-- "未佩戴安全带报警",
	-- "未佩戴反光衣报警",
	-- "火焰报警",
	-- "烟雾报警",
	-- "消防设施检测",
	-- "杂物堆放",
	-- "车辆禁停", --10
	-- "车辆离开",
	-- "人员徘徊",
	-- "翻墙检测",
	-- "入侵",
	-- "越界",
	-- "人员离开",
	-- "摔倒检测",
	-- "抽烟检测",
	-- "打电话",
	-- "看手机", --20
	-- "人员奔跑",
	-- "睡岗检测",
	-- "人员离岗",
	-- "人员聚众",
	-- "人员扭打",
	-- "超员",
	-- "少员",
	-- "非机动车禁停",
	-- "非机动车离开",
	-- "骑车未带头盔", --30
	-- "机动车超数",
	-- "机动车少数",
	-- "危化品车禁入",
	-- "骑摩托车加油",
	-- "卸油不规范",
	-- "正在作业标识",
	-- "人员滞留",
	-- "人员求救",
	-- "人脸识别报警"
}

ConstantParse.model["en"] = {
	-- "Snap",
	-- "Safecap",
	-- "Mask",
	-- "Work clothes",
	-- "Safe belt",
	-- "Reflective clothing",
	-- "Flame",
	-- "Smog",
	-- "Fire fighting facilities",
	-- "Mess stacking",
	-- "No parking", --10
	-- "Vehicle left",
	-- "Wander",
	-- "Over wall",
	-- "Intrusion",
	-- "Tripwire",
	-- "Human left",
	-- "Fall",
	-- "Smorking",
	-- "Call",
	-- "Watch phone", --20
	-- "Run",
	-- "Sleep on duty",
	-- "Off duty",
	-- "Gathering",
	-- "Fight",
	-- "Over staff",
	-- "Less staff",
	-- "Cycle forbit",
	-- "Cycle left",
	-- "Riding without cap", --30
	-- "Vehicle over",
	-- "Vehicle less",
	-- "Special vehicle forbid",
	-- "Drive motorcyle in petrol station",
	-- "Oil trucks operation not right",
	-- "Working sign",
	-- "Retention",
	-- "Helpup",
	-- "Face recognize alarm"
}

ConstantParse.model["ko"] = {}
ConstantParse.model["zh-tw"] = {}

-- 获取数据模型表数据
function ConstantParse.getTableModel()
	sql = "select * from AlarmType"
	res = cpp.sql_select(sql)
	json_table = JSON:decode(res)
	m = {}
	if(json_table["count"] > 0) then
		for i=1, #json_table["data"] do
			-- print(json_table["data"][i]["name"])
			table.insert(m, json_table["data"][i]["name"])
			table.insert(m, json_table["data"][i]["e_name"])
			table.insert(ConstantParse.model['zh-cn'], json_table["data"][i]["name"])
			table.insert(ConstantParse.model['zh-tw'], json_table["data"][i]["name"])
			table.insert(ConstantParse.model['en'], json_table["data"][i]["e_name"])
			table.insert(ConstantParse.model['ko'], json_table["data"][i]["e_name"])
		end
	end
end

function ConstantParse.findIndexByName(str, lang)
	local index = 0
	for i=1, #ConstantParse.model[lang] do
		if(ConstantParse.model[lang][i] == str) then
			index = i
		end
	end
	return index
end

function ConstantParse.getModelName(str,lang)
	local i = ConstantParse.findIndexByName(str,lang)
	-- 0时未找到匹配，显示抓拍数据
	if(i == 0) then
		result = ' where subType in ("抓拍", "Snap") '
	else
		result = ConstantParse.getConditionByIndex(i)
	end
	return result
end

function ConstantParse.getConditionByIndex(int)
	local res = {}
	local result = {}
	res[1] = ConstantParse.model['zh-cn'][int]
	res[2] = ConstantParse.model['en'][int]
	result[1] = res
	result[2] = ConstantParse.spellIn('subType', res)
	return result[2]
end

function ConstantParse.spellIn(field, arr)
	if(#arr == 0) then
		return ''
	end
	if(#arr == 1) then
		return ' where '..field..'='..arr[1]
	else
		str = ' where '..field..' in ('
		s = ''
		for i=1, #arr do
			s = s.."'"..arr[i].."'"..','
		end
		s = string.sub(s, 1, string.len(s) - 1)
		-- print('-----------', s)
		str = str..s..') '
		return str
	end
	
end

return ConstantParse