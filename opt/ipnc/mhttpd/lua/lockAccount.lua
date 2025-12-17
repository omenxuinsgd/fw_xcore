cpp=require("cpp")
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
function lockAccountaction(url,context)
	json_table = JSON:decode(context)
	local jsondata = i18n.isLogin(json_table.token)
	i18n.setLocale(json_table.lang)
	if(jsondata["status"] == 200) then
		sql = string.format("update UserInfo set count = 0 where username = \'%s\';", json_table.username)
		res = cpp.sql_noselect(sql)
		jsonstr = {}
		jsonstr["data"] = {}
		if(res==1) then
			jsonstr["status"]=200
			jsonstr["msg"]= json_table.username .. i18n.t("Unlock")
		else
			jsonstr["status"]=201
			jsonstr["msg"]= i18n.t('Fail')
		end
			return JSON:encode(jsonstr)
	else
		return JSON:encode(jsondata)
	end
	
end