-- 引入函数库
cpp = require("cpp")
-- 引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
function addLogaction(url,context)
	json_table = JSON:decode(context)
	i18n.setLocale(json_table.lang)
	sqltxt = string.format("replace into Logs(id,type,desc,ip,time) values(null, \"%s\", \"%s\", \"%s\", \"%s\");",
	json_table.type,
	json_table.desc,
	json_table.ip,
	json_table.time)
	ret=cpp.sql_noselect(sqltxt)
	jsonstr={}
	if(ret==1) then
	  jsonstr["status"]=200
	  jsonstr["msg"]= i18n.t('AddSuc')
	else
	    jsonstr["status"]=201
	  jsonstr["msg"]= i18n.t('AddFail')
	end
	--返回必须是字符串
	return JSON:encode(jsonstr)
end