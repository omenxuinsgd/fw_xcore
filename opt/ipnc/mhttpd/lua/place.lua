--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
ConstantParse = (loadfile "lua/constant.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function placeaction(url,context)
	 local param = JSON:decode(context) or {lang='zh-cn'}
		ConstantParse.getTableModel()
   --返回的是字符串
   local info = cpp.sql_select("select a.chn,a.chnName,a.type,a.rtsp,a.enable,a.deviceId,a.deviceType,a.connectMode,a.point,a.codeMode,a.osd,b.name,b.e_name,b.e_target,b.target, IFNULL(c.name,'') as points from Place as a left join ChnType as b on a.type=b.id left join Chn as c on a.point=c.id limit 16;");
   --return info;
   json_table=JSON:decode(info)
   
   if(json_table["count"] > 0) then
		   for i = 1, #json_table["data"] do 
				 
				 json_table["data"][i]["chn"]    = tonumber(json_table["data"][i]["chn"])
				 json_table["data"][i]["enable"] = tonumber(json_table["data"][i]["enable"])
				 json_table["data"][i]["type"]   = tonumber(json_table["data"][i]["type"])
					sqltxt = string.format("select a.*,b.name,b.e_name,b.e_target,b.target from (select * from AlgRules where chn = %d) as a left join ChnType as b on a.algType=b.id;",
						tonumber(json_table["data"][i]["chn"]))
						ruleInfo = cpp.sql_select(sqltxt)
						js = JSON:decode(ruleInfo)
						for j = 1, #js["data"] do
						if(js["data"][j]["ruleIndex"]=='1') then
							json_table["data"][i]["rule1"] = js["data"][j]["name"]
							json_table["data"][i]["ruleEnable1"] = tonumber(js["data"][j]["ruleEnable"])
							json_table["data"][i]["e_rule1"] = js["data"][j]["e_name"]
							local rule = JSON:decode(js["data"][j]["algRule"])
							local alertcar = dealAlgRule(rule, "alertcarform", param.lang)
							local alerthuman = dealAlgRule(rule, "alerthumanform", param.lang)
							local safehuman = dealAlgRule(rule, "safehumanform", param.lang)
							local safethings = dealAlgRule(rule, "safethingsform", param.lang)
							-- print(alertcar, alerthuman, safehuman, safethings)
							json_table["data"][i]["algRule1"] = {alertcar=alertcar, alerthuman=alerthuman, safehuman=safehuman, safethings=safethings}
						else
							json_table["data"][i]["rule2"] = js["data"][j]["name"]
							json_table["data"][i]["ruleEnable2"] = tonumber(js["data"][j]["ruleEnable"])
							json_table["data"][i]["e_rule2"] = js["data"][j]["e_name"]
							local rule = JSON:decode(js["data"][j]["algRule"] )
							json_table["data"][i]["algRule2"] = dealAlgRule(rule, "behavierform", param.lang)
							end
						end
		   end 
    end
  
   --返回必须是字符串
   return JSON:encode(json_table)
   --return xxx;
end

function dealAlgRule(tables, key,lang)
	if(lang == nil) then
		lang = 'zh-cn'
	else
		if(lang == 'ko') then
			lang = 'en'
		end
		if(lang == 'zh-tw') then
			lang = 'zh-cn'
		end
	end
	local algRule = {}
	if tables[key] ~= nil and tables[key]["subAlarm"] ~= nil then
		subalarm = tables[key]["subAlarm"]
	else
		return {i18n.t('DataLoss')}
	end
	if subalarm[1] ~= nil and tables[key]["enable"] == 1 then
		-- print('===============',ConstantParse.model["en"][1])
		for i=1, #subalarm do
			local index = subalarm[i]["index"]
			-- print(ConstantParse.model["en"][index+1], '-------------------------------------------------------',index)
			-- table.insert(algRule, ConstantParse.model["en"][index+1])
			-- algRule = algRule .. ConstantParse.model["zh-cn"][index+1]..','
			table.insert(algRule, ConstantParse.model[lang][index+1])
		end
	end
	-- algRule = string.sub(algRule, 1, string.len(algRule) - 1)
	return algRule
end