local config = require("codereview.config")
local log = require("codereview.log")
local http = require("codereview.ai.providers.http")
local M = {}

function M.run(prompt, callback, opts)
  local cfg = config.get()
  if not cfg.ai.enabled then
    callback(nil, "AI review is disabled in config")
    return
  end

  local pcfg = cfg.ai.custom_url or {}
  local url = (pcfg.url):gsub("/$", "")
  local basic_payload = pcfg.base_payload or {}
  local prompt_key = pcfg.prompt_key or "prompt"
  local body = vim.tbl_deep_extend("force",
    basic_payload,
    {
      [prompt_key] = prompt
    })

  log.debug("AI custom_url: sending request, basic=" .. vim.inspect(basic_payload))
  return http.post_json(url, pcfg.headers or {}, body, function(response, err)
    if err then
      callback(nil, err)
      return
    end
    local text
    if response then
      text = pcfg.on_success(response)
    end
    if not text then
      callback(nil, "Unexpected response format from " .. url)
      return
    end
    log.debug("AI custom_url: completed, output length=" .. #text)
    callback(text)
  end)
end

return M
