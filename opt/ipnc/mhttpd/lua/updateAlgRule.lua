--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/updateAlgRule
function updateAlgRuleaction(url,context)
   json_table=JSON:decode(context)
	 i18n.setLocale(json_table.lang)
   sqltxt = string.format("update AlgRules set algType=%d,algRule = \'%s\' where chn = %d and ruleIndex = %d",
   json_table.algType,
	 JSON:encode(json_table.algRule),
	 json_table.chn,
   json_table.ruleIndex)
   
   ret=cpp.sql_noselect(sqltxt)
   jsonstr={}
   if(ret==1) then
     jsonstr["status"]=200
	   jsonstr["msg"]= i18n.t("UpdateSuc")
   else
     jsonstr["status"]=201
	   jsonstr["msg"]= i18n.t('UpdateFail')
   end

   --返回必须是字符串
   return JSON:encode(jsonstr)
end