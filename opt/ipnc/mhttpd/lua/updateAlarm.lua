-- 导入函数库
cpp = require('cpp')
-- json解析库
JSON = (loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
function updateAlarmaction(url,context)
	json = JSON:decode(context)
	i18n.setLocale(json.lang)
	if(json.id==nil) then
		sqltxt = string.format("insert into AlarmType(name,belong,target,enable, display, e_name, e_target,desc) values(\"%s\",%d,\"%s\",%d, %d, \"%s\", \"%s\",\'%s\');",json.name,json.belong,json.target,1, json.display,json.e_name, json.e_target, json.desc)
		sql = "insert into AudioFiles(path,fileName) values ('无','无');"
		r = cpp.sql_noselect(sql)
	else
		sqltxt = string.format("update AlarmType set name = \"%s\",belong=%d,enable=%d,display=%d, e_name=\"%s\", e_target=\"%s\", target=\"%s\", desc=\'%s\' where id = %d",
		json.name,
		json.belong,
		json.enable,
		json.display,
		json.e_name,
		json.e_target,
		json.target,
		json.desc,
		json.id)
		r = 1
	end
	ret = cpp.sql_noselect(sqltxt)
	jsonstr = {}
	if(ret==1 and r==1) then 
		jsonstr["status"] = 200
		jsonstr["msg"] = i18n.t("AddEdit")
		-- jsonstr['sql'] = sqltxt
	else 
		jsonstr["status"] = 201
		jsonstr["msg"] = i18n.t("Failed")
	end
	return JSON:encode(jsonstr)
end