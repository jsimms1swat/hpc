log_prefix = 'slurm_job_submit'

function _find_in_str(str, arg)
	if str ~= nil then
		return string.find(str,arg)
	else
		return false
	end
end

function _log_user_and_debug(fmt, ...)
	--[[
	    Different messages logged to end user should be associated
	    unique return code, to make those properly displayed in case
	    of modification of array job.
  	--]]

	--[[ Implicit definition of arg was removed in Lua 5.2 --]]
	local arg = {...}

	--[[
	--  Returning a message to user from slurm_job_modify is supported
	--  since Slurm 23.02, using it in older versions will result in
	--  an error message in slurmctld logs.
	--  In older versions of Lua - prior to Lua 5.2 you may need to use
	--  unpack as a built-in instead of table.unpack
	]]--

	slurm.log_user(fmt, table.unpack(arg))
	slurm.log_debug(fmt, table.unpack(arg))
end

function slurm_job_submit(job_desc, part_list, submit_uid)

	--[[
	   Don't block any activity from root.
	   This may make reproduction of user errors difficult
	--]]
	if submit_uid == 0 then
		return slurm.SUCCESS
	end

  if job_desc['partition'] == "interactive" then
     local time_limit = job_desc['time_limit']
     if (time_limit > (5 * 60)) then
        _log_user_and_debug("Interactive jobs longer than 5 hours are forbidden")
        return slurm.ESLURM_INVALID_TIME_LIMIT
     end
  end

	if _find_in_str(job_desc['tres_per_node'], "gpu") or
	   _find_in_str(job_desc['tres_per_task'], "gpu") or
	   _find_in_str(job_desc['tres_per_socket'], "gpu") or
	   _find_in_str(job_desc['tres_per_job'], "gpu") then
	   	job_desc.partition = 'gpu'
		_log_user_and_debug("%s: Setting partition to: %s",
				    log_prefix,
				    job_desc.partition)
	end

	if job_desc['name'] == "MAINT" then
		_log_user_and_debug("%s: JobName=MAINT reserved. Please use a different name.", log_prefix);
		return slurm.ERROR
	end

	return slurm.SUCCESS
end

function slurm_job_modify(job_desc, job_ptr, part_list, modify_uid)
	return slurm.SUCCESS
end
