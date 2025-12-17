--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function delCapaction(url,context)
   json_table=JSON:decode(context)
	 local lang = 'zh-cn'
	 if(json_table.lang ~= nil) then
	 	lang = json_table.lang
	 end
	 i18n.setLocale(lang)
   sqltxt = string.format("delete from %s where id=%d",json_table.table,json_table.id)

   ret=cpp.sql_noselect(sqltxt)
   jsonstr={}
   if(ret==1) then
     jsonstr["status"]=200
	   jsonstr["msg"]= i18n.t('DelSuc')
		 str = 'table:'..(json_table.table)..'，'..'id:'..(json_table.id)..'，'..i18n.t('DelSuc')
		 i18n.addLog(i18n.t('Operation'), str, 'localhost')
   else
     jsonstr["status"]=201
	   jsonstr["msg"]= i18n.t('DelFail')
   end
   return JSON:encode(jsonstr)
end