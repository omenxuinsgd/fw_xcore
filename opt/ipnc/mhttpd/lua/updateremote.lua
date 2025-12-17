--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
 function updateremoteaction(url,context)
    json_table=JSON:decode(context)
	  i18n.setLocale(json_table.lang)
		sqltxt = string.format("replace into Remote(id,ws,wsInterval,ntpEnable,domain,retry,ntpInterval,custom,zone,time) values(%d,\"%s\",%d, %d, \"%s\", %d, %d,\"%s\",\"%s\",%d);",
			json_table.id,
			json_table.ws,
			json_table.wsInterval,
			json_table.ntpEnable,
			json_table.domain,
			json_table.retry,
			json_table.ntpInterval,
			json_table.custom,
			json_table.zone,
			json_table.time)
   ret=cpp.sql_noselect(sqltxt)
   jsonstr={}
   if(ret==1) then
     jsonstr["status"]=200
	   jsonstr["msg"]= i18n.t("AddEdit")
   else
     jsonstr["status"]=201
	   jsonstr["msg"]= i18n.t("Failed")
   end
   --返回必须是字符串
   return JSON:encode(jsonstr)
   --JSON:encode(json_table)
   --return xxx;
end