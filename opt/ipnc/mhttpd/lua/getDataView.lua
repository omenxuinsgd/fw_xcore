--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/getDataView 就会执行到getDataViewaction
function getDataViewaction(url,context)
	jsontable = JSON:decode(context)
	if(jsontable.way=='day') then
		dataCount = cpp.sql_select("select t1.channelNum,t2.alarmNum,t3.captureNum,t4.modelNum,t5.personNum,t6.carNum,t7.perimeterAlarmHuman,t8.perimeterAlarmCar,t9.safe,t10.abnormalEnvironment,t11.abnormalBehaviour,t12.regCache,t12.capCache,t13.faceRecordTotal,t14.vehicleRecordTotal, t15.faceRecordNum,t16.medicalNum from (select count(*) as channelNum from Place where chn < 16) as t1, (select count(*) as alarmNum from Alertcap where time between datetime('now','start of day','0 seconds') and datetime('now','start of day','+1 days','-1 seconds')) as t2,(select(select count(*) from Facecap where time between datetime('now','start of day','0 seconds') and datetime('now','start of day','+1 days','-1 seconds'))+(select count(*) from Human where time between datetime('now','start of day','0 seconds') and datetime('now','start of day','+1 days','-1 seconds'))+(select count(*) from Vehicle where time between datetime('now','start of day','0 seconds') and datetime('now','start of day','+1 days','-1 seconds'))+(select count(*) from Cycle where time between datetime('now','start of day','0 seconds') and datetime('now','start of day','+1 days','-1 seconds'))+(select count(*) from CarNo where time between datetime('now','start of day','0 seconds') and datetime('now','start of day','+1 days','-1 seconds')) as captureNum) as t3,(select count(*) as modelNum from AlarmType where belong in (3,4,5,6)) as t4,(select count(*) as personNum from Persons) as t5,(select count(*) as carNum from Car) as t6,(select count(*) as perimeterAlarmHuman from Alertcap where rule = '周界人' and time between datetime('now','start of day','0 seconds') and datetime('now','start of day','+1 days','-1 seconds')) as t7,(select count(*) as perimeterAlarmCar from Alertcap where rule = '周界车' and time between datetime('now','start of day','0 seconds') and datetime('now','start of day','+1 days','-1 seconds')) as t8,(select count(*) as safe from Alertcap where rule = '人员违规' and time between datetime('now','start of day','0 seconds') and datetime('now','start of day','+1 days','-1 seconds')) as t9,(select count(*) as abnormalEnvironment from Alertcap where rule = '异常环境' and time between datetime('now','start of day','0 seconds') and datetime('now','start of day','+1 days','-1 seconds')) as t10,(select count(*) as abnormalBehaviour from Alertcap where rule = '异常行为' and time between datetime('now','start of day','0 seconds') and datetime('now','start of day','+1 days','-1 seconds')) as t11, (select regCache,capCache from ParamsSet where id = 1) as t12,(select count(*) as faceRecordTotal from FaceRecord where time between datetime('now','start of day','0 seconds') and datetime('now','start of day','+1 days','-1 seconds')) as t13,(select count(*) as vehicleRecordTotal from VehicleRecord where time between datetime('now','start of day','0 seconds') and datetime('now','start of day','+1 days','-1 seconds')) as t14, (select count(*) as faceRecordNum from Human where time between datetime('now', 'start of day','0 seconds') and datetime('now', 'start of day', '+1 days', '-1 seconds')) as t15, (select count(*) as medicalNum from Medical where createTime between datetime('now', 'start of day','0 seconds') and datetime('now', 'start of day', '+1 days', '-1 seconds')) as t16;")
		-- print('-------------------->day', dataCount)
	elseif(jsontable.way=='week') then
		dataCount = cpp.sql_select("select t1.channelNum,t2.alarmNum,t3.captureNum,t4.modelNum,t5.personNum,t6.carNum,t7.perimeterAlarmHuman,t8.perimeterAlarmCar,t9.safe,t10.abnormalEnvironment,t11.abnormalBehaviour,t12.regCache,t12.capCache,t13.faceRecordTotal,t14.vehicleRecordTotal, t15.faceRecordNum,t16.medicalNum from (select count(*) as channelNum from Place where chn < 16) as t1, (select count(*) as alarmNum from Alertcap where time between datetime('now','start of day','-6 days') and datetime('now','start of day','+1 days','-1 seconds')) as t2,(select(select count(*) from Facecap where time between datetime('now','start of day','-6 days') and datetime('now','start of day', '+1 days','-1 seconds'))+(select count(*) from Human where time between datetime('now','start of day','-6 days') and datetime('now','start of day', '+1 days','-1 seconds'))+(select count(*) from Vehicle where time between datetime('now','start of day','-6 days') and datetime('now','start of day', '+1 days','-1 seconds'))+(select count(*) from Cycle where time between datetime('now','start of day','-6 days') and datetime('now','start of day', '+1 days','-1 seconds'))+(select count(*) from CarNo where time between datetime('now','start of day','-6 days') and datetime('now','start of day', '+1 days','-1 seconds')) as captureNum) as t3,(select count(*) as modelNum from AlarmType where belong in (3,4,5,6)) as t4,(select count(*) as personNum from Persons) as t5,(select count(*) as carNum from Car) as t6,(select count(*) as perimeterAlarmHuman from Alertcap where rule = '周界人' and time between datetime('now','start of day','+1 days','-1 seconds') and datetime('now','start of day','-6 days')) as t7,(select count(*) as perimeterAlarmCar from Alertcap where rule = '周界车' and time between datetime('now','start of day','+1 days','-1 seconds') and datetime('now','start of day','-6 days')) as t8,(select count(*) as safe from Alertcap where rule = '人员违规' and time between datetime('now','start of day', '+1 days','-1 seconds') and datetime('now','start of day','-6 days')) as t9,(select count(*) as abnormalEnvironment from Alertcap where rule = '异常环境' and time between datetime('now','start of day','+1 days','-1 seconds') and datetime('now','start of day','-6 days')) as t10,(select count(*) as abnormalBehaviour from Alertcap where rule = '异常行为' and time between datetime('now','start of day','+1 days','-1 seconds') and datetime('now','start of day','-6 days')) as t11, (select regCache,capCache from ParamsSet where id = 1) as t12,(select count(*) as faceRecordTotal from FaceRecord where time between datetime('now','start of day','+1 days','-1 seconds') and datetime('now','start of day','-6 days')) as t13,(select count(*) as vehicleRecordTotal from VehicleRecord where time between datetime('now','start of day','+1 days','-1 seconds') and datetime('now','start of day','-6 days')) as t14, (select count(*) as faceRecordNum from Human where time between datetime('now', 'start of day', '-6 days') and datetime('now', 'start of day','+1 days', '-1 seconds')) as t15, (select count(*) as medicalNum from Medical where createTime between datetime('now', 'start of day', '-6 days') and datetime('now', 'start of day','+1 days', '-1 seconds')) as t16;")
		-- print('-------------------->week', dataCount)
	elseif(jsontable.way=='month') then
		dataCount = cpp.sql_select("select t1.channelNum,t2.alarmNum,t3.captureNum,t4.modelNum,t5.personNum,t6.carNum,t7.perimeterAlarmHuman,t8.perimeterAlarmCar,t9.safe,t10.abnormalEnvironment,t11.abnormalBehaviour,t12.regCache,t12.capCache,t13.faceRecordTotal,t14.vehicleRecordTotal, t15.faceRecordNum,t16.medicalNum from (select count(*) as channelNum from Place where chn < 16) as t1, (select count(*) as alarmNum from Alertcap where time between datetime('now','start of day','-29 days') and datetime('now','start of day','+1 days','-1 seconds')) as t2,(select(select count(*) from Facecap where time between datetime('now','start of day','-29 days') and datetime('now','start of day','+1 days','-1 seconds'))+(select count(*) from Human where time between datetime('now','start of day','-29 days') and datetime('now','start of day','+1 days','-1 seconds'))+(select count(*) from Vehicle where time between datetime('now','start of day','-29 days') and datetime('now','start of day','+1 days','-1 seconds'))+(select count(*) from Cycle where time between datetime('now','start of day','-29 days') and datetime('now','start of day','+1 days','-1 seconds'))+(select count(*) from CarNo where time between datetime('now','start of day','-29 days') and datetime('now','start of day','+1 days','-1 seconds')) as captureNum) as t3,(select count(*) as modelNum from AlarmType where belong in (3,4,5,6)) as t4,(select count(*) as personNum from Persons) as t5,(select count(*) as carNum from Car) as t6,(select count(*) as perimeterAlarmHuman from Alertcap where rule = '周界人' and time between datetime('now','start of day','+1 days','-1 seconds') and datetime('now','start of day','-29 days')) as t7,(select count(*) as perimeterAlarmCar from Alertcap where rule = '周界车' and time between datetime('now','start of day','+1 days','-1 seconds') and datetime('now','start of day','-29 days')) as t8,(select count(*) as safe from Alertcap where rule = '人员违规' and time between datetime('now','start of day','+1 days','-1 seconds') and datetime('now','start of day','-29 days')) as t9,(select count(*) as abnormalEnvironment from Alertcap where rule = '异常环境' and time between datetime('now','start of day','+1 days','-1 seconds') and datetime('now','start of day','-29 days')) as t10,(select count(*) as abnormalBehaviour from Alertcap where rule = '异常行为' and time between datetime('now','start of day','+1 days','-1 seconds') and datetime('now','start of day','-29 days')) as t11, (select regCache,capCache from ParamsSet where id = 1) as t12,(select count(*) as faceRecordTotal from FaceRecord where time between datetime('now','start of day','+1 days','-1 seconds') and datetime('now','start of day','-29 days')) as t13,(select count(*) as vehicleRecordTotal from VehicleRecord where time between datetime('now','start of day','+1 days','-1 seconds') and datetime('now','start of day','-29 days')) as t14, (select count(*) as faceRecordNum from Human where time between datetime('now', 'start of day','-29 days') and datetime('now', 'start of day','+1 days', '-1 seconds')) as t15, (select count(*) as medicalNum from Medical where createTime between datetime('now', 'start of day','-29 days') and datetime('now', 'start of day','+1 days', '-1 seconds')) as t16;")
		-- print('-------------------->month', dataCount)
	elseif(jsontable.way == 'all') then
		dataCount = cpp.sql_select("select t1.channelNum,t2.alarmNum,t3.captureNum,t4.modelNum,t5.personNum,t6.carNum,t7.perimeterAlarmHuman,t8.perimeterAlarmCar,t9.safe,t10.abnormalEnvironment,t11.abnormalBehaviour,t12.regCache,t12.capCache,t13.faceRecordTotal,t14.vehicleRecordTotal, t15.faceRecordNum, t16.medicalNum from (select count(*) as channelNum from Place where chn < 16) as t1, (select count(*) as alarmNum from Alertcap) as t2,(select(select count(*) from Facecap)+(select count(*) from Human)+(select count(*) from Vehicle)+(select count(*) from Cycle)+(select count(*) from CarNo) as captureNum) as t3,(select count(*) as modelNum from AlarmType where belong in (3,4,5,6)) as t4,(select count(*) as personNum from Persons) as t5,(select count(*) as carNum from Car) as t6,(select count(*) as perimeterAlarmHuman from Alertcap where rule = '周界人') as t7,(select count(*) as perimeterAlarmCar from Alertcap where rule = '周界车') as t8,(select count(*) as safe from Alertcap where rule = '人员违规') as t9,(select count(*) as abnormalEnvironment from Alertcap where rule = '异常环境') as t10,(select count(*) as abnormalBehaviour from Alertcap where rule = '异常行为') as t11, (select regCache,capCache from ParamsSet where id = 1) as t12, (select count(*) as faceRecordTotal from FaceRecord) as t13,(select count(*) as vehicleRecordTotal from VehicleRecord) as t14, (select count(*) as faceRecordNum from Human) as t15, (select count(*) as medicalNum from Medical) as t16;")
		-- print('-------------------->all', dataCount)
	end
	  alarmCount = cpp.sql_select("select count(*) as total from Alertcap;")
		captureCount = cpp.sql_select("select count(*) as total from Human;")
		faceRecordCount = cpp.sql_select("select count(*) as total from  FaceRecord;")
		vehicleRecordCount = cpp.sql_select("select count(*) as total from VehicleRecord;")
		parkinson = cpp.sql_select("select count(*) as total from Medical where type = 'parkinson'")
		heartRate = cpp.sql_select("select count(*) as total from Medical where type = 'heart_rate'")
		cerebralInfarction = cpp.sql_select("select count(*) as total from Medical where type = 'cerebra_infarction'")
		expression = cpp.sql_select("select count(*) as total from Medical where type = 'express'")
		bloodoxygen = cpp.sql_select("select count(*) as total from Medical where type = 'bloodoxygen'")
		bloodpressure = cpp.sql_select("select count(*) as total from Medical where type = 'bloodpressure'")
		medicalCount = cpp.sql_select("select count(*) as total from Medical;")
		temperature = cpp.sql_select("select count(*) as total from Medical where type = 'temperature';")
		json = {}
		if(dataCount ~= nil and JSON:decode(dataCount)["count"] == 0) then
			json["data"] = {}
		else
			local dataview = JSON:decode(dataCount)["data"]
			dataview[1]["abnormalBehaviour"] = tonumber(dataview[1]["abnormalBehaviour"])
			dataview[1]["abnormalEnvironment"] = tonumber(dataview[1]["abnormalEnvironment"])
			dataview[1]["alarmNum"] = tonumber(dataview[1]["alarmNum"])
			dataview[1]["capCache"] = tonumber(dataview[1]["capCache"])
			dataview[1]["captureNum"] = tonumber(dataview[1]["captureNum"])
			dataview[1]["carNum"] = tonumber(dataview[1]["carNum"])
			dataview[1]["channelNum"] = tonumber(dataview[1]["channelNum"])
			dataview[1]["faceRecordNum"] = tonumber(dataview[1]["faceRecordNum"])
			dataview[1]["faceRecordTotal"] = tonumber(dataview[1]["faceRecordTotal"])
			dataview[1]["medicalNum"] = tonumber(dataview[1]["medicalNum"])
			dataview[1]["perimeterAlarmCar"] = tonumber(dataview[1]["perimeterAlarmCar"])
			dataview[1]["perimeterAlarmHuman"] = tonumber(dataview[1]["perimeterAlarmHuman"])
			dataview[1]["personNum"] = tonumber(dataview[1]["personNum"])
			dataview[1]["regCache"] = tonumber(dataview[1]["regCache"])
			dataview[1]["safe"] = tonumber(dataview[1]["safe"])
			dataview[1]["vehicleRecordTotal"] = tonumber(dataview[1]["vehicleRecordTotal"])
			dataview[1]["modelNum"] = tonumber(dataview[1]["modelNum"])
			json['data'] = dataview
		end
		-- print('=====================================>',alarmCount,captureCount)
		if(JSON:decode(alarmCount)["count"]==0) then
			json["alarmCount"] = {}
		else
			local d = JSON:decode(alarmCount)["data"]
			json["alarmCount"] = tonumber(d[1]["total"])
		end
		if(JSON:decode(captureCount)["count"] == 0) then
			json["captureCount"] = {}
		else
			local d1 = JSON:decode(captureCount)["data"]
			json["captureCount"] = tonumber(d1[1]["total"])
		end
		if(JSON:decode(faceRecordCount)["count"] == 0) then
			json["faceRecordCount"] = {}
		else
			local d2 = JSON:decode(faceRecordCount)["data"]
			json['faceRecordCount'] = tonumber(d2[1]["total"])
		end
		if(JSON:decode(vehicleRecordCount)["count"] == 0) then
			json["vehicleRecord"] = {}
		else
			local d3 = JSON:decode(vehicleRecordCount)["data"]
			json["vehicleRecordCount"] = tonumber(d3[1]["total"])
		end
		if(JSON:decode(heartRate)["count"] == 0) then
			json["heartRate"] = {}
		else
			local d3 = JSON:decode(heartRate)["data"]
			json["heartRate"] = tonumber(d3[1]["total"])
		end
		if(JSON:decode(parkinson)["count"] == 0) then
			json["parkinson"] = {}
		else
			local d3 = JSON:decode(parkinson)["data"]
			json["parkinson"] = tonumber(d3[1]["total"])
		end
		if(JSON:decode(cerebralInfarction)["count"] == 0) then
			json["cerebralInfarction"] = {}
		else
			local d3 = JSON:decode(cerebralInfarction)["data"]
			json["cerebralInfarction"] = tonumber(d3[1]["total"])
		end
		if(JSON:decode(expression)["count"] == 0) then
			json["vehicleRecord"] = {}
		else
			local d3 = JSON:decode(expression)["data"]
			json["expression"] = tonumber(d3[1]["total"])
		end
		if(JSON:decode(bloodoxygen)["count"] == 0) then
			json["bloodoxygen"] = {}
		else
			local d3 = JSON:decode(bloodoxygen)["data"]
			json["bloodoxygen"] = tonumber(d3[1]["total"])
		end
		if(JSON:decode(bloodpressure)["count"] == 0) then
			json["bloodpressure"] = {}
		else
			local d3 = JSON:decode(bloodpressure)["data"]
			json["bloodpressure"] = tonumber(d3[1]["total"])
		end
		if(JSON:decode(medicalCount)["count"] == 0) then
			json["medicalCount"] = {}
		else
			local d3 = JSON:decode(medicalCount)["data"]
			json["medicalCount"] = tonumber(d3[1]["total"])
		end
		if(JSON:decode(temperature)["count"] == 0) then
			json["temperature"] = {}
		else
			local d3 = JSON:decode(temperature)["data"]
			json["temperature"] = tonumber(d3[1]["total"])
		end
		jsonstr = {}
		jsonstr['status'] = 200
		jsonstr["data"] = json
   --返回必须是字符串
   return JSON:encode(jsonstr)
   -- return count
end