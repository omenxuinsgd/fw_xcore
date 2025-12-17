--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function delChnaction(url,context)
   json_table=JSON:decode(context)
	 i18n.setLocale(json_table.lang)
   sqltxt = string.format("delete from Chn where id=%d;",json_table.id)

   ret=cpp.sql_noselect(sqltxt)
   jsonstr={}
   if(ret==1) then
		 sql = string.format('update Place set point = "" where point = %d;',json_table.id)
		 cpp.sql_noselect(sql)
     jsonstr["status"]=200
	   jsonstr["msg"]= i18n.t('DelSuc')
   else
     jsonstr["status"]=201
	   jsonstr["msg"]= i18n.t('DelFail')
   end
   --返回必须是字符串
   return JSON:encode(jsonstr)
   --JSON:encode(json_table)
   --return xxx;
end