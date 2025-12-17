--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
function excutesqlaction(url,context)
		json_table = JSON:decode(context)
		i18n.setLocale(json_table.lang)
		if(string.find(json_table.sql,'select',1) ~= nil) then
			info = cpp.sql_select(json_table.sql)
			--返回必须是字符串
			return info
		else
		  res = cpp.sql_noselect(json_table.sql)
			jsonstr = {}
			if(res~=1) then
				jsonstr["status"]=200
				josnstr["msg"] = i18n.t("Suc")
			else
			  jsonstr["status"] = 201
				jsonstr["msg"] = i18n.t("Fail")
			end
			return JSON:encode(jsonstr)
		end 
end