-- lazy.nvim
return {
	{
		"dwmkerr/whatsapp.nvim",
    -- "jugarpeupv/whatsapp.nvim",
		-- dir = vim.fn.expand("~/projects/whatsapp.nvim/wt-main"),
    build = "make build",
		enabled = true,
		-- cmd = { "Whatsapp" },
    cmd = { "WhatsApp" },
		keys = {
			{ "<leader>wa", "<cmd>WhatsApp<cr>" },
		},
		config = function()
      vim.opt.rtp:append(vim.fn.stdpath("data") .. "/lazy/whatsapp.nvim/dist")
      vim.cmd("runtime! plugin/whatsapp.lua")
      require("whatsapp").setup()
			-- require("whatsapp").setup({
			-- 	encryption = "gpg",
			-- 	lock_on_focus_lost = true,
			-- 	    lock_on_resume = true,     -- lock after a system suspend/wake
			-- })
		end,
	},
}
