-- 导入函数库
cpp = require("cpp")
-- json库
JSON = (loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
function delAlarmTypeaction(url,context)
	json_table=JSON:decode(context)
	i18n.setLocale(json_table.lang)
	sql = string.format("delete from AudioFiles where id = %d",json_table.id)
	sqltxt = string.format("delete from AlarmType where id=%d;",json_table.id)
	r = cpp.sql_noselect(sql)
	ret=cpp.sql_noselect(sqltxt)
	jsonstr={}
	if(r==1 and ret==1) then
	  jsonstr["status"]=200
	  jsonstr["msg"] = i18n.t('DelSuc')
	else
	  jsonstr["status"]=201
	  jsonstr["msg"]= i18n.t('DelFail')
	end
	return JSON:encode(jsonstr)
end
