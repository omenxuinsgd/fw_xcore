--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/addPerson 就会执行到addPersonaction
 function addPersonaction(url,context)
    json_table=JSON:decode(context)
		i18n.setLocale(json_table.lang)
		if(json_table.id ~= nil) then
			sqltxt = string.format("replace into Persons(id,faceImg,imageId,token,desc,dept,name,gender,telphone,deptName,unit,parkId,list) values (%d,\"%s\",\"%s\",\"%s\",\"%s\",%d,\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",%d,%d);",
			json_table.id,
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
		else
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
		end

   ret=cpp.sql_noselect(sqltxt)
   jsonstr={}
   if(ret==1) then
     jsonstr["status"]=200
		 if(json_table.id ~= nil) then
			 jsonstr["msg"]= i18n.t('EditSuc')
		 else
			 jsonstr["msg"]= i18n.t('AddSuc')
		 end
   else
     jsonstr["status"]=201
		 if(json_table.id ~= nil) then
			jsonstr["msg"]= i18n.t('EditFail')
		 else
			jsonstr["msg"]= i18n.t('AddFail')
		 end
   end
   -- 返回必须是字符串
   return JSON:encode(jsonstr)
end