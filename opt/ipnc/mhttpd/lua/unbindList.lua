-- 引入函数库
cpp = require("cpp")
-- 引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
function unbindListaction(url,context)
	json_table = JSON:decode(context)
	i18n.setLocale(json_table.lang)
	sqltxt = string.format("update Persons set list = 0 where id = %d;",
	json_table.id)
	ret=cpp.sql_noselect(sqltxt)
	jsonstr={}
	if(ret==1) then
	  jsonstr["status"]=200
	  jsonstr["msg"]= i18n.t('UnbindOk')
	else
	    jsonstr["status"]=201
	  jsonstr["msg"]= i18n.t('UnbindFail')
	end
	--返回必须是字符串
	return JSON:encode(jsonstr)
end