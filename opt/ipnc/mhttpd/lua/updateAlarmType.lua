-- 引入函数库
cpp = require('cpp')
-- 引入json库
JSON = (loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
-- http://127.0.0.1:10010/Api2/updateAlarmType 就会执行此接口
function updateAlarmTypeaction(url,context)
	json_table = JSON:decode(context)
	i18n.setLocale(json_table.lang)
	sqltxt = string.format('replace into AlarmType(id,name,belong,target,alarmCount,alarmTime,loop,enable,display,e_name,e_target,desc) values(%d,\"%s\",%d,\"%s\",%d,%d,%d,%d,%d,\"%s\",\"%s\",\'%s\');',
	json_table.id,
	json_table.name,
	json_table.belong,
	json_table.target,
	json_table.alarmCount,
	json_table.alarmTime,
	json_table.loop,
	json_table.enable,
	json_table.display,
	json_table.e_name,
	json_table.e_target,
	json_table.desc)
	ret = cpp.sql_noselect(sqltxt)
	jsonstr = {}
	if(json_table.fileName~=nil and json_table.path~=nil) then
		sql = string.format('update AudioFiles set fileName=\"%s\",path=\"%s\" where id = %d;',
		json_table.fileName,
		json_table.path,
		json_table.id)
		ret1 = cpp.sql_noselect(sql)
		if(ret1 == 1) then
			jsonstr["status"] = 200
			jsonstr["msg"] = i18n.t('AddEdit')
		else
			jsonstr["status"] = 201
			jsonstr["msg"] = i18n.t("Failed")
		end
		return JSON:encode(jsonstr)
	end
	if(ret==1) then 
		jsonstr["status"] = 200
		jsonstr["msg"] = i18n.t('AddEdit')
	else 
		jsonstr["status"] = 201
		jsonstr['sql'] = sqltxt
		jsonstr["msg"] = i18n.t("Failed")
	end
	return JSON:encode(jsonstr)
end