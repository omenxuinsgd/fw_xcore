--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
 function insertPersonaction(url,context)
    json_table=JSON:decode(context)
		i18n.setLocale(json_table.lang)
		sqltxt = string.format("insert into Persons(faceImg,imageId,token,desc,dept,name,gender,telphone,deptName,unit,parkId,list) values (\"%s\",\"%s\",\"%s\",\"%s\",%d,\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",%d,%d);",
		 json_table.faceImg,
		 json_table.imageId,
		 json_table.token,
		 json_table.desc,
		 json_table.dept,
		 json_table.name,
		 json_table.gender,
		 json_table.telphone,
		 json_table.deptName,
		 json_table.unit,
		 json_table.parkId,
		 json_table.list)

   ret=cpp.sql_noselect(sqltxt)
   jsonstr={}
   if(ret==1) then
     jsonstr["status"]=200
	   jsonstr["msg"]= i18n.t('AddSuc')
   else
     jsonstr["status"]=201
	   jsonstr["msg"]= i18n.t('AddFail')
   end
   -- 返回必须是字符串
   return JSON:encode(jsonstr)
end