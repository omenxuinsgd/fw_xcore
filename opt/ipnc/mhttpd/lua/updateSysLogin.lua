--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function updateSysLoginaction(url,context)
   json_table=JSON:decode(context)
	 i18n.setLocale(json_table.lang)
   sqltxt = string.format("update ParamsSet set auth=%d,loginLimit=%d,unlockTime=%d where id = %d;",
   json_table.auth,
   json_table.loginLimit,
   json_table.unlockTime,
	 json_table.id)
   
   ret=cpp.sql_noselect(sqltxt)
   jsonstr={}
   if(ret==1) then
     jsonstr["status"]=200
	   jsonstr["msg"]= i18n.t('UpdateSuc')
   else
     jsonstr["status"]=201
	   jsonstr["msg"]= i18n.t("UpdateFail")
   end
   --返回必须是字符串
   return JSON:encode(jsonstr)
   --JSON:encode(json_table)
   --return xxx;
end