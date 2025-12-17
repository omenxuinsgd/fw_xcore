-- 引入函数库
cpp = require("cpp")
-- 引入JSON解析库
JSON = (loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
function bulkCommonParamsaction(url, context)
	json_table = JSON:decode(context)
	i18n.setLocale(json_table.lang)
	resp = {}
	local info = cpp.sql_select("select * from AlgRules where chn in ("..json_table.chn..")")
	local parseJson = JSON:decode(info)
	if(parseJson["count"] > 0) then
		for i = 1, #parseJson["data"] do 
			local json = JSON:decode(parseJson["data"][i]["algRule"])
			if(parseJson["data"][i]["ruleIndex"] == "2") then
				if(json_table.alarmInterval ~= nil) then
					json["behavierform"]["alarmInterval"] = json_table.alarmInterval
				end
				if(json_table.threshold ~= nil) then
					json["behavierform"]["threshold"] = json_table.threshold
				end
				if(json_table.targetSize ~= nil) then
					json["behavierform"]["targetSize"] = json_table.targetSize
				end
				if(json_table.reliablity ~= nil) then
					json["behavierform"]["reliablity"] = json_table.reliablity
				end
				if(json_table.threshold ~= nil) then
					json["behavierform"]["threshold"] = json_table.threshold
				end
				if(json_table.timeRange ~= nil) then
					json["behavierform"]["timeRange"] = json_table.timeRange
				end
				if(json_table.enable ~= nil) then
					json["behavierform"]["enable"] = json_table.enable
				end
				-- 更新行为规则
				local chn = tonumber(parseJson["data"][i]["chn"])
				local ruleIndex = tonumber(parseJson["data"][i]["ruleIndex"])
				
				sqltxt = string.format("update AlgRules set algRule = \'%s\' where chn = %d and ruleIndex = %d;",JSON:encode(json), chn, ruleIndex)
				-- print(sqltxt, '----------------------')
				ret=cpp.sql_noselect(sqltxt)
			else
				-- 处理全结构化规则
				if(json_table.alarmInterval ~= nil) then
					json["alerthumanform"]["alarmInterval"] = json_table.alarmInterval
					json["alertcarform"]["alarmInterval"] = json_table.alarmInterval
					json["safehumanform"]["alarmInterval"] = json_table.alarmInterval
					json["safethingsform"]["alarmInterval"] = json_table.alarmInterval
					
				end
				if(json_table.threshold ~= nil) then
					json["alerthumanform"]["threshold"] = json_table.threshold
					json["alertcarform"]["threshold"] = json_table.threshold
					json["safehumanform"]["threshold"] = json_table.threshold
					json["safethingsform"]["threshold"] = json_table.threshold
					
				end
				if(json_table.targetSize ~= nil) then
					json["alerthumanform"]["targetSize"] = json_table.targetSize
					json["alertcarform"]["targetSize"] = json_table.targetSize
					json["safehumanform"]["targetSize"] = json_table.targetSize
					json["safethingsform"]["targetSize"] = json_table.targetSize
					
				end
				if(json_table.reliablity ~= nil) then
					json["alerthumanform"]["reliablity"] = json_table.reliablity
					json["alertcarform"]["reliablity"] = json_table.reliablity
					json["safehumanform"]["reliablity"] = json_table.reliablity
					json["safethingsform"]["reliablity"] = json_table.reliablity
					
				end
				if(json_table.threshold ~= nil) then
					json["alerthumanform"]["threshold"] = json_table.threshold
					json["alertcarform"]["threshold"] = json_table.threshold
					json["safehumanform"]["threshold"] = json_table.threshold
					json["safethingsform"]["threshold"] = json_table.threshold
					
				end
				if(json_table.timeRange ~= nil) then
					json["alerthumanform"]["timeRange"] = json_table.timeRange
					json["alertcarform"]["timeRange"] = json_table.timeRange
					json["safehumanform"]["timeRange"] = json_table.timeRange
					json["safethingsform"]["timeRange"] = json_table.timeRange
					
				end
				if(json_table.enable ~= nil) then
					json["alerthumanform"]["enable"] = json_table.enable
					json["alertcarform"]["enable"] = json_table.enable
					json["safehumanform"]["enable"] = json_table.enable
					json["safethingsform"]["enable"] = json_table.enable
				end
				
				local chn = tonumber(parseJson["data"][i]["chn"])
				local ruleIndex = tonumber(parseJson["data"][i]["ruleIndex"])
				
				sqltxt = string.format("update AlgRules set algRule = \'%s\' where chn = %d and ruleIndex = %d;",JSON:encode(json), chn, ruleIndex)
				-- print(sqltxt, '----------------------')
				ret=cpp.sql_noselect(sqltxt)
			end
		end
		
	end
	resp.msg = i18n.t('UpdateSuc')
	-- resp.data = parseJson
	resp.status = 200
	return JSON:encode(resp)
end