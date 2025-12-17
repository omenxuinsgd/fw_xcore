--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function updateRuleEnableaction(url,context)
   json_table=JSON:decode(context)
	 i18n.setLocale(json_table.lang)
	 jsonstr={}
	 if(json_table.lang == nil or json_table.enable == nil or json_table.chn == nil or json_table.ruleIndex == nil) then
			jsonstr["status"] = 203
			jsonstr["msg"] = i18n.t('ParamsError')
			return JSON:encode(jsonstr)
	 end
	 local vtype = type(json_table.chn)
	 if(vtype == 'number') then
		sqltxt = string.format("update AlgRules set ruleEnable = %d where chn = %d and ruleIndex=%d;",
		json_table.enable,
		json_table.chn,
		json_table.ruleIndex)
		
	 else
		sqltxt = string.format("update AlgRules set ruleEnable = %d where chn in (%s) and ruleIndex=%d;",
		json_table.enable,
		json_table.chn,
		json_table.ruleIndex)
		
	 end
   
   ret=cpp.sql_noselect(sqltxt)
   if(ret==1) then
     jsonstr["status"]=200
	   jsonstr["msg"]= i18n.t('UpdateSuc')
   else
     jsonstr["status"]=201
	   jsonstr["msg"]= i18n.t("UpdateFail")
   end
   --返回必须是字符串
   return JSON:encode(jsonstr)

end