--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/addPerson 就会执行到addPersonaction
 function addPortraitLibraryaction(url,context)
    json_table=JSON:decode(context)
		i18n.setLocale(json_table.lang)
		if(json_table["id"] ~= nil) then
			sqltxt = string.format("replace into PortraitLibrary(id,name,idx,createTime) values (%d,\"%s\",%d,\"%s\");",
			 json_table.id,
			 json_table.name,
			 json_table.idx,
			 json_table.createTime
			 )
			 else 
			 sqltxt = string.format("insert into PortraitLibrary(name,idx,createTime) values (\"%s\",%d,\"%s\");",
			  json_table.name,
			  json_table.idx,
			  json_table.createTime
			  )
			end
			

   ret=cpp.sql_noselect(sqltxt)
	 jsonstr={}
   if(ret==1) then
     jsonstr["status"]=200
		 jsonstr["msg"]= i18n.t('AddEdit')
   else
     jsonstr["status"]=201
		 jsonstr["msg"]= i18n.t('Failed')
   end
   -- 返回必须是字符串
   return JSON:encode(jsonstr)
end