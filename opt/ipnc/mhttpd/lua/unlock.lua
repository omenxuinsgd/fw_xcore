cpp=require("cpp")
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
function unlockaction(url,context)
	i18n.setLocale('zh-cn')
	sql = string.format("update UserInfo set count = 0 where username = \'%s\';", 'admin')
	res = cpp.sql_noselect(sql)
	jsonstr = {}
	jsonstr["data"] = {}
	if(res==1) then
		jsonstr["status"]=200
		jsonstr["msg"]= 'admin' .. i18n.t("Unlock")
	else
		jsonstr["status"]=201
		jsonstr["msg"]= i18n.t('Fail')
	end
	return JSON:encode(jsonstr)
	
end