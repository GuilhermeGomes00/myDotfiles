local M = {}

local release = vim.fn.filereadable("/etc/os-release") == 1 and vim.fn.readfile("/etc/os-release", "", 100) or {}
M.nixos = vim.iter(release):any(function(line)
  return line:match('^ID="?nixos"?$') ~= nil
end)

return M
