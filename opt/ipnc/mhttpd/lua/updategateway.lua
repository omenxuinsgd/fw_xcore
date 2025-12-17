--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
 function updategatewayaction(url,context)
    json_table=JSON:decode(context)
		i18n.setLocale(json_table.lang)
		sqltxt = string.format("replace into Gateway(id,gateway_code,gateway_name,supplier,gateway_type,gateway_model,install_date,frequncey,state) values(%d,\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",%d,%d);",
			json_table.id,
			json_table.gateway_code,
			json_table.gateway_name,
			json_table.supplier,
			json_table.gateway_type,
			json_table.gateway_model,
			json_table.install_date,
			json_table.frequncey,
			json_table.state)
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