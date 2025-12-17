--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/setChnAndRule 就会执行到action
function setChnAndRuleaction(url,context)
  json_table=JSON:decode(context)
	i18n.setLocale(json_table.lang or 'zh-cn')
	local allChn = json_table.place
	if allChn == nil then
		return JSON:encode({
			status = 203,
			message = i18n.t('Fail')
		})
	end
	local allRule = json_table.rule
	if allRule == nil then
		return JSON:encode({
			status = 203,
			message = i18n.t('Fail')
		})
	end
	local resultChn = 0
	local resultRule = 0
	for i = 1, #allChn do
		local chn = allChn[i]
		sqlChn = string.format("replace into Place(chn,chnName,type,rtsp,enable,deviceId, deviceType, connectMode, codeMode, point, osd) values(%d, \"%s\", %d, \"%s\", %d, \"%s\", \"%s\", \"%s\", \"%s\", \"%s\", \"%s\");",
		tonumber(chn.chn),
		chn.chnName,
		tonumber(chn.type),
		chn.rtsp,
		tonumber(chn.enable),
		chn.deviceId,
		chn.deviceType,
		chn.connectMode,
		chn.codeMode,
		chn.point,
		chn.osd)
		local res = cpp.sql_noselect(sqlChn)
		if res == 1 then
			resultChn = resultChn + 1
		end
			print(resultChn,'--------------resultChn',#allChn)

	end
	cpp.sql_noselect('delete from AlgRules')

	for j = 1, #allRule do
		local rule = allRule[j]
			sqlRule = string.format("replace into AlgRules(chn,algType,ruleIndex,ruleEnable,algRule) values(%d, %d, %d, %d, \'%s\');",
			tonumber(rule.chn),
			tonumber(rule.algType),
			tonumber(rule.ruleIndex),
			tonumber(rule.ruleEnable),
			rule.algRule)
			local ret=cpp.sql_noselect(sqlRule)
			if ret == 1 then
				resultRule = resultRule + 1
			end
	end
	
	if resultChn == #allChn and resultRule == #allRule then
		return JSON:encode({
			status = 200,
			message = i18n.t('Suc')
		})
	else
		return JSON:encode({
			status = 201,
			message = i18n.t('Fail')
		})
	end
end