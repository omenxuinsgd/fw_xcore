--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function updateAlgRulesaction(url,context)
   --return info;
   json_table=JSON:decode(context)
	 i18n.setLocale(json_table.lang)
   sqltxt = string.format("insert into AlgRules(chn,algType,ruleIndex,ruleEnable,algRule ) values (%d,%d,%d,%d,\'%s\');",
   json_table.chn,
   json_table.algType,
   json_table.ruleIndex,
   json_table.ruleEnable,
   json_table.algRule)
   
   ret=cpp.sql_noselect(sqltxt)
   jsonstr={}
   if(ret==1) then
     jsonstr["status"]=200
	   jsonstr["msg"]= i18n.t("AddSuc")
   else
     jsonstr["status"]=201
	   jsonstr["msg"]= i18n.t("AddFail")
   end

   --返回必须是字符串
   return JSON:encode(jsonstr)
   --JSON:encode(json_table)
   --return xxx;
end