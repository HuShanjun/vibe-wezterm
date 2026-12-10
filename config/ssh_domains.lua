-- SSH 域：内置 SSH 客户端，按 Leader+o 可直接选域连接
local M = {}

function M.apply(config)
	-- Ssh2 后端：对密码认证支持更好，连接更稳
	config.ssh_backend = "Ssh2"

	config.ssh_domains = {
		-- 改成本机 ~/.ssh/config 里的 Host 别名即可自动导入（推荐）
		-- { name = "my-server", ssh_option = { identityfile = "~/.ssh/id_ed25519" }, remote_address = "example.com:22", username = "myuser" },
	}
end

return M
