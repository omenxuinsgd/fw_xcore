--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/updataplace 就会执行到updataplaceaction
function updataplaceaction(url,context)
   json_table=JSON:decode(context)
	 i18n.setLocale(json_table.lang)
	 check_sql_res = cpp.sql_select("select chn from Place order by chn desc limit 1;")
	 if(JSON:decode(check_sql_res)["count"] > 0) then
			res = tonumber(JSON:decode(check_sql_res)["data"][1]["chn"])
	 else
			res = 0
	 end
	 jsonstr={}
	 if(res > 0) then
			if(json_table.chn <= res and json_table.way == 'add') then
					 local jsonadd = {}
					 jsonstr['status'] = 201
					 jsonstr["msg"] = i18n.t("OperaFail")..json_table.chn..i18n.t("ChannelExists")
					 return JSON:encode(jsonstr)
			end
			if(json_table.chn > res and json_table.way == 'edit') then
					 jsonstr["status"] = 201
					 jsonstr["msg"] = i18n.t('Channel')..json_table.chn..i18n.t('ChannelNotExists')
					 return JSON:encode(jsonstr)
			end
			if((res+1) ~= json_table.chn and json_table.way == 'add') then
					 jsonstr["status"] = 201
					 jsonstr["msg"] = i18n.t('AddChannel')..(res+1)..i18n.t("Channel")
					 return JSON:encode(jsonstr)
			end
		
	 end
		sqltxt = string.format("replace into Place(chn,chnName,type,rtsp,enable,deviceId,deviceType,connectMode,codeMode,point,osd) values (%d,\"%s\",%d,\"%s\",%d,\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\");",
		json_table.chn,
		json_table.chnName,
		json_table.type,
		json_table.rtsp,
		json_table.enable,
		json_table.deviceId,
		json_table.deviceType,
		json_table.connectMode,
		json_table.codeMode,
		json_table.point,
		json_table.osd)
		-- add regcoThreshold default 80 by 2024-03-25
		rule1 = '{"alertcarform":{"alarmInterval":{"h":0,"m":15,"s":5},"cooldown_duration":905,"duration":5,"enable":0,"points":[],"extendArea":{"areaAlarmType":[],"area":[]},"subAlarm":[],"targetSize":[5,50],"threshold":{"m":0,"s":5},"timeRange":["00:00:00","00:00:00"],"extendTimeRange":{"timeAlarmType":[],"timeRange":[["00:00:00","00:00:00"]]},"voiceEnable":1,"reliablity":80,"specialVehicleType":[]},"alerthumanform":{"alarmInterval":{"h":0,"m":15,"s":5},"cooldown_duration":905,"duration":5,"enable":0,"points":[],"extendArea":{"areaAlarmType":[],"area":[]},"subAlarm":[],"targetSize":[5,50],"threshold":{"m":0,"s":5},"timeRange":["00:00:00","00:00:00"],"extendTimeRange":{"timeAlarmType":[],"timeRange":[["00:00:00","00:00:00"]]},"voiceEnable":1,"overLimit":10,"lessLimit":1,"reliablity":80,"retentionLimit":1,"bGlobalOverLimit":0,"bGlobalLessLimit":0},"allform":{"captureMode":3,"cycleQuility":50,"enable":1,"faceQuility":50,"humanQuility":50,"maxPushNumber":1,"pushMode":2,"target":[{"index":25},{"index":26}],"vehicleQuility":45,"targetMinWidth":30,"targetMinHeight":30},"captureform":{"enable":0,"captureIntervel":{"h":0,"m":0,"s":5},"capture_duration":5,"timeRange":["00:00:00","00:00:00"],"extendTimeRange":{"timeRange":[["00:00:00","00:00:00"]]},"alarmSnapOriginal":0},"faceform":{"bestStrangerUpload":1,"bindDept":[],"blur":60,"captureMode":2,"enable":0,"livenessEnable":1,"livenessThreshold":50,"maxPushNumber":1,"minFace":35,"minHuman":45,"pitch":45,"pushInterval":500,"pushMode":2,"retryCount":5,"retryRecogInterval":5,"roll":45,"strangerRetryCount":2,"target":[{"index":30},{"index":31}],"yaw":35,"alarmMode":1,"associatedLibrary":1,"recogThreshold":80},"safehumanform":{"alarmInterval":{"h":0,"m":15,"s":5},"cooldown_duration":905,"duration":5,"enable":0,"points":[],"extendArea":{"areaAlarmType":[],"area":[]},"subAlarm":[],"targetSize":[5,50],"threshold":{"m":0,"s":5},"timeRange":["00:00:00","00:00:00"],"extendTimeRange":{"timeAlarmType":[],"timeRange":[["00:00:00","00:00:00"]]},"voiceEnable":1,"overLimit":10,"lessLimit":10,"colorDress":[],"onlyCheckDressUpper":1,"reliablity":80,"wearOkAlarm":0},"safethingsform":{"alarmInterval":{"h":0,"m":15,"s":5},"cooldown_duration":905,"duration":5,"enable":0,"points":[],"extendArea":{"areaAlarmType":[],"area":[]},"subAlarm":[],"targetSize":[5,50],"threshold":{"m":0,"s":5},"timeRange":["00:00:00","00:00:00"],"extendTimeRange":{"timeAlarmType":[],"timeRange":[["00:00:00","00:00:00"]]},"voiceEnable":1,"cache":3,"reliablity":80,"deviation":10,"messStack":[]}}'
		-- add targetMinWidth targetMinHeight default 30 by 2023-07-01
		rule2 = '{"behavierform":{"alarmInterval":{"h":0,"m":15,"s":5},"cooldown_duration":905,"duration":5,"enable":0,"gatheringNum":10,"points":[],"extendArea":{"areaAlarmType":[],"area":[]},"subAlarm":[],"targetSize":[5,50],"threshold":{"m":0,"s":5},"timeRange":["00:00:00","00:00:00"],"extendTimeRange":{"timeAlarmType":[],"timeRange":[["00:00:00","00:00:00"]]},"voiceEnable":1,"reliablity":80,"offDutyThreshold":{"h":"0","m":"0","s":"5"},"offDutyDuration":5}}'
		-- add offDutyThreshold offDutyDuration by 2023-07-27
		ret=cpp.sql_noselect(sqltxt)
		if(ret==1) then
			--规则1
			sql1 = string.format("insert into AlgRules(chn,algType,ruleIndex,ruleEnable,algRule ) values(%d,%d,%d,%d,\'%s\');",
			json_table.chn, 2, 1, 1, rule1)
			--规则2
			sql2 = string.format("insert into AlgRules(chn,algType,ruleIndex,ruleEnable,algRule ) values(%d,%d,%d,%d,\'%s\');",
			json_table.chn, 6, 2, 0, rule2)
			
			if(json_table.way == 'add') then
				ret1 = cpp.sql_noselect(sql1)
				ret2 = cpp.sql_noselect(sql2)
				if(ret1==1 and ret2==1) then
					jsonstr["status"]=200
					jsonstr["msg"] = i18n.t('AddSuc')
				else
					jsonstr["status"]=202
					jsonstr["msg"] = i18n.t('FailRules')
				end
			else
				jsonstr["status"]=200
				jsonstr["msg"] = i18n.t('EditSuc')
			end
		else
			jsonstr["status"]=201
			jsonstr["msg"] = i18n.t('Failed')
		end
		cpp.place_chage()
	-- 返回必须是字符串
		return JSON:encode(jsonstr)
end