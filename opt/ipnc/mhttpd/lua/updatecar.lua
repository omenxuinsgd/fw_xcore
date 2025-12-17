--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
 function updatecaraction(url,context)
    json_table=JSON:decode(context)
	  i18n.setLocale(json_table.lang)
		sqltxt = string.format("replace into Car(id,vehicleImg,type,name,unit,carNo,deptName,gender,telphone) values(%d,\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\");",
			json_table.id,
			json_table.vehicleImg,
			json_table.type,
			json_table.name,
			json_table.unit,
			json_table.carNo,
			json_table.deptName,
			json_table.gender,
			json_table.telphone)
   ret=cpp.sql_noselect(sqltxt)
   jsonstr={}
   if(ret==1) then
       jsonstr["status"]=200
	   jsonstr["msg"]= i18n.t('AddEdit')
   else
       jsonstr["status"]=201
	   jsonstr["msg"]= i18n.t("Failed")
   end
   --返回必须是字符串
   return JSON:encode(jsonstr)
   --JSON:encode(json_table)
   --return xxx;
end