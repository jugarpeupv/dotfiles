return {
	{
		-- "sudo-tee/opencode.nvim",
		-- enabled = true,
		"jugarpeupv/opencode.nvim",
		dir = "~/projects/opencode.nvim/wt-main/",
		config = function()
			local nvim_icon = vim.fn.expand("~/.config/nvim/assets/nvim.png")
			-- Default configuration with all available options
			require("opencode").setup({
				preferred_picker = "telescope",
				program_status = { enabled = true, tmux = false },
				preferred_completion = "blink",
				default_global_keymaps = false,
				default_mode = "build",
				debug = {
					enabled = true,
					capture_streamed_events = false,
					show_ids = true,
					highlight_changed_lines = false,
					highlight_changed_lines_timeout_ms = 120,
					quick_chat = {
						keep_session = false,
						set_active_session = false,
					},
				},
				-- server = false,
				hooks = {
					on_question_asked = function(session)
						-- The OpenCode server broadcasts session events to every
						-- connected client, so without this guard a session that
						-- finished in another Neovim instance notifies here too.
						-- Only notify for sessions this instance owns (open in a
						-- tab), which also covers their child/subagent sessions.
						local tabs = require("opencode.state").session_tabs
						if not (session and session.id and tabs.find_by_session_id(session.id)) then
							return
						end

						local cwd = (session.location and session.location.directory)
							or session.directory
							or vim.fn.getcwd()
						local parts = vim.split(cwd, "/")
						local repo = table.concat({ parts[#parts - 1], parts[#parts] }, "/")
						local time = os.date("%H:%M")
						local msg = time .. " Opencode needs input "
						if repo ~= "" then
							msg = msg .. " in:\n" .. repo
						end
						-- opcional: detalle del permiso
						vim.fn.jobstart({
							"terminal-notifier",
							"-title",
							"Neovim",
							"-message",
							msg,
							"-contentImage",
							nvim_icon,
							-- "-sound",
							-- "Ping",
						}, { detach = true })
					end,
					on_permission_requested = function(session)
						-- The OpenCode server broadcasts session events to every
						-- connected client, so without this guard a session that
						-- finished in another Neovim instance notifies here too.
						-- Only notify for sessions this instance owns (open in a
						-- tab), which also covers their child/subagent sessions.
						local tabs = require("opencode.state").session_tabs
						if not (session and session.id and tabs.find_by_session_id(session.id)) then
							return
						end

						local cwd = (session.location and session.location.directory)
							or session.directory
							or vim.fn.getcwd()
						local parts = vim.split(cwd, "/")
						local repo = table.concat({ parts[#parts - 1], parts[#parts] }, "/")
						local time = os.date("%H:%M")
						local msg = time .. " Opencode needs permission "
						if repo ~= "" then
							msg = msg .. " in:\n" .. repo
						end
						-- opcional: detalle del permiso
						vim.fn.jobstart({
							"terminal-notifier",
							"-title",
							"Neovim",
							"-message",
							msg,
							"-contentImage",
							nvim_icon,
							-- "-sound",
							-- "Ping",
						}, { detach = true })
					end,
					on_done_thinking = function(session)
						-- The OpenCode server broadcasts session events to every
						-- connected client, so without this guard a session that
						-- finished in another Neovim instance notifies here too.
						-- Only notify for sessions this instance owns (open in a
						-- tab), which also covers their child/subagent sessions.
						local tabs = require("opencode.state").session_tabs
						if not (session and session.id and tabs.find_by_session_id(session.id)) then
							return
						end

						local cwd = (session.location and session.location.directory)
							or session.directory
							or vim.fn.getcwd()
						local parts = vim.split(cwd, "/")
						local repo = table.concat({ parts[#parts - 1], parts[#parts] }, "/")
						local time = os.date("%H:%M")
						local msg = time .. " Opencode finished "
						if repo ~= "" then
							msg = msg .. " in:\n" .. repo
						end
						vim.fn.jobstart({
							"terminal-notifier",
							"-title",
							"Neovim",
							"-message",
							msg,
							"-contentImage",
							nvim_icon,
							-- vim.fn.expand("~/nvim.png"),
						}, { detach = true })
					end,
				},
				keymap = {
					session_diff = {
						list = {
							["<CR>"] = { "activate", desc = "Open file or toggle folder" },
							["gf"] = { "open_file", desc = "Open working-tree file in a new tab" },
							["<Tab>"] = { "next_file", desc = "Next file" },
							["<S-Tab>"] = { "prev_file", desc = "Previous file" },
							["R"] = { "toggle_range", desc = "Choose message range", nowait = true },
							["r"] = false,
							["<BS>"] = { "toggle_view", desc = "Toggle diff layout" },
							["p"] = false,
							["q"] = { "close", desc = "Close diff", nowait = true },
							["g?"] = { "toggle_help", desc = "Toggle keymap help" },
						},
						messages = {
							["<CR>"] = { "activate", desc = "Review selected range" },
							["R"] = { "toggle_range", desc = "Return to files" },
							["r"] = false,
							["f"] = { "mark_from", desc = "Mark range start" },
							["t"] = { "mark_to", desc = "Mark range end" },
							["K"] = { "show_message_preview", desc = "Preview message" },
							["<Esc>"] = { "toggle_range", desc = "Return to files" },
							["q"] = { "toggle_range", desc = "Return to files", nowait = true },
							["g?"] = { "toggle_help", desc = "Toggle keymap help" },
						},
						preview = {
							["gf"] = { "open_file", desc = "Open working-tree file in a new tab" },
							["<Tab>"] = { "next_file", desc = "Next file" },
							["<S-Tab>"] = { "prev_file", desc = "Previous file" },
							["q"] = { "close", desc = "Close diff", nowait = true },
							["<BS>"] = { "toggle_view", desc = "Toggle diff layout" },
							["p"] = false,
							["g?"] = { "toggle_help", desc = "Toggle keymap help" },
							["C"] = {
								"add_comment",
								mode = { "n", "x" },
								desc = "Add or edit review comment",
								nowait = true,
							},
							["c"] = false,
							["dc"] = { "delete_comment", desc = "Delete review comment" },
							[")"] = { "next_comment", desc = "Next review comment" },
							["("] = { "prev_comment", desc = "Previous review comment" },
						},
						comment = {
							["<CR>"] = { "submit_comment", mode = "n", desc = "Save review comment" },
							["<C-s>"] = { "submit_comment", mode = { "n", "i" }, desc = "Save review comment" },
							["q"] = { "cancel_comment", desc = "Cancel review comment", nowait = true },
							["<Esc>"] = { "cancel_comment", desc = "Cancel review comment" },
						},
						message_preview = {
							["q"] = { "hide_message_preview", desc = "Close message preview", nowait = true },
							["<Esc>"] = { "hide_message_preview", desc = "Close message preview" },
							["g?"] = { "toggle_help", desc = "Toggle keymap help" },
						},
						help = {
							["g?"] = { "toggle_help" },
							["q"] = { "toggle_help", nowait = true },
							["<Esc>"] = { "toggle_help" },
						},
					},
					editor = {
						["<leader>od"] = {
							"diff_open",
							desc = "Open diff view",
						},
						["<M-m>"] = {
							"toggle",
							desc = "Toggle Opencode window",
						},
						["<D-m>"] = {
							"toggle",
							desc = "Toggle Opencode window",
						},
						["<leader>oI"] = {
							"open_input_new_session",
							desc = "Open input (new session)",
						},
						["<leader>oN"] = {
							"open_session_tab",
							desc = "Open new Opencode session tab",
						},
						["<leader>o<"] = {
							"prev_session_tab",
							desc = "Previous Opencode session tab",
						},
						["<leader>o>"] = {
							"next_session_tab",
							desc = "Next Opencode session tab",
						},
						["<leader>o?"] = {
							"select_session_tab",
							desc = "Select Opencode session tab",
						},
						["<leader>o1"] = {
							"select_session_tab",
							{ 1 },
							desc = "Select Opencode session tab 1",
						},
						["<leader>o2"] = {
							"select_session_tab",
							{ 2 },
							desc = "Select Opencode session tab 2",
						},
						["<leader>o3"] = {
							"select_session_tab",
							{ 3 },
							desc = "Select Opencode session tab 3",
						},
						["<leader>o4"] = {
							"select_session_tab",
							{ 4 },
							desc = "Select Opencode session tab 4",
						},
						["<leader>o5"] = {
							"select_session_tab",
							{ 5 },
							desc = "Select Opencode session tab 5",
						},
						["<leader>o6"] = {
							"select_session_tab",
							{ 6 },
							desc = "Select Opencode session tab 6",
						},
						["<leader>o7"] = {
							"select_session_tab",
							{ 7 },
							desc = "Select Opencode session tab 7",
						},
						["<leader>o8"] = {
							"select_session_tab",
							{ 8 },
							desc = "Select Opencode session tab 8",
						},
						["<leader>o9"] = {
							"select_session_tab",
							{ 9 },
							desc = "Select Opencode session tab 9",
						},
						["<leader>oP"] = {
							"configure_provider",
							desc = "Configure provider",
						},
						["<leader>oS"] = {
							"select_session",
							desc = "Select session",
						},
						["<leader>oH"] = {
							"select_history",
							desc = "Select from history",
						},
						["<leader>oT"] = {
							"timeline",
							desc = "Session timeline",
						},
						["<leader>oQ"] = {
							"close_session_tab",
							desc = "Close current Opencode session tab",
						},
						["<leader>o/"] = {
							"quick_chat",
							mode = { "n", "x" },
							desc = "Quick chat with current context",
						},
						["<leader>oC"] = {
							function()
								require("opencode.state").jobs.clear_server()
							end,
						},

						-- ['<leader>og']  = { 'toggle',                                            desc = 'Toggle Opencode window' },
						-- ['<leader>oi']  = { 'open_input',                                        desc = 'Open input window' },
						-- ['<leader>oI']  = { 'open_input_new_session',                            desc = 'Open input (new session)' },
						-- ['<leader>oN']  = { 'open_session_tab',                                  desc = 'Open new Opencode session tab' },
						-- ['<leader>o<']  = { 'prev_session_tab',                                  desc = 'Previous Opencode session tab' },
						-- ['<leader>o>']  = { 'next_session_tab',                                  desc = 'Next Opencode session tab' },
						-- ['<leader>o?']  = { 'select_session_tab',                                desc = 'Select Opencode session tab' },
						-- ['<leader>o1']  = { 'select_session_tab', { 1 },                          desc = 'Select Opencode session tab 1' },
						-- ['<leader>o2']  = { 'select_session_tab', { 2 },                          desc = 'Select Opencode session tab 2' },
						-- ['<leader>o3']  = { 'select_session_tab', { 3 },                          desc = 'Select Opencode session tab 3' },
						-- ['<leader>o4']  = { 'select_session_tab', { 4 },                          desc = 'Select Opencode session tab 4' },
						-- ['<leader>o5']  = { 'select_session_tab', { 5 },                          desc = 'Select Opencode session tab 5' },
						-- ['<leader>o6']  = { 'select_session_tab', { 6 },                          desc = 'Select Opencode session tab 6' },
						-- ['<leader>o7']  = { 'select_session_tab', { 7 },                          desc = 'Select Opencode session tab 7' },
						-- ['<leader>o8']  = { 'select_session_tab', { 8 },                          desc = 'Select Opencode session tab 8' },
						-- ['<leader>o9']  = { 'select_session_tab', { 9 },                          desc = 'Select Opencode session tab 9' },
						-- ['<leader>oh']  = { 'select_history',                                    desc = 'Select from history' },
						-- ['<leader>oo']  = { 'open_output',                                       desc = 'Open output window' },
						-- ['<leader>ot']  = { 'toggle_focus',                                      desc = 'Toggle focus' },
						-- ['<leader>oT']  = { 'timeline',                                          desc = 'Session timeline' },
						-- ['<leader>oq']  = { 'close',                                             desc = 'Close Opencode window' },
						-- ['<leader>oQ']  = { 'close_session_tab',                                 desc = 'Close current Opencode session tab' },
						-- ['<leader>os']  = { 'select_session',                                    desc = 'Select session' },
						-- ['<leader>oS']  = { 'navigate_session_tree', { 'child', 'picker' },     desc = 'Select child session' },
						-- ['<leader>oP']  = { 'navigate_session_tree', { 'parent' },              desc = 'Go to parent session' },
						-- ['<leader>oB']  = { 'navigate_session_tree', { 'sibling', 'picker' },   desc = 'Select sibling session' },
						-- ['<leader>oR']  = { 'rename_session',                                    desc = 'Rename session' },
						-- ['<leader>op']  = { 'configure_provider',                                desc = 'Configure provider' },
						-- ['<leader>oV']  = { 'configure_variant',                                 desc = 'Configure model variant' },
						-- ['<leader>oY']  = { 'add_visual_selection',         mode = { 'v' },      desc = 'Add visual selection to context' },
						-- ["<leader>oa"] = {
						-- 	"add_visual_selection_inline",
						-- 	mode = { "v" },
						-- 	desc = "Insert visual selection inline into input",
						-- },
						-- ['<leader>oz']  = { 'toggle_zoom',                                       desc = 'Toggle zoom' },
						-- ['<leader>ov']  = { 'paste_image',                                       desc = 'Paste image from clipboard' },
						-- ['<leader>od']  = { 'diff_open',                                         desc = 'Open diff view' },
						-- ['<leader>o]']  = { 'diff_next',                                         desc = 'Next diff' },
						-- ['<leader>o[']  = { 'diff_prev',                                         desc = 'Previous diff' },
						-- ['<leader>oc']  = { 'diff_close',                                        desc = 'Close diff view' },
						-- ['<leader>ora'] = { 'diff_revert_all_last_prompt',                       desc = 'Revert all (last prompt)' },
						-- ['<leader>ort'] = { 'diff_revert_this_last_prompt',                      desc = 'Revert this (last prompt)' },
						-- ['<leader>orA'] = { 'diff_revert_all',                                   desc = 'Revert all changes' },
						-- ['<leader>orT'] = { 'diff_revert_this',                                  desc = 'Revert this change' },
						-- ['<leader>orr'] = { 'diff_restore_snapshot_file',                        desc = 'Restore file snapshot' },
						-- ['<leader>orR'] = { 'diff_restore_snapshot_all',                         desc = 'Restore all snapshots' },
						-- ['<leader>ox']  = { 'swap_position',                                     desc = 'Swap window position' },
						-- ['<leader>otr'] = { 'toggle_reasoning_output',                           desc = 'Toggle reasoning output' },
						-- ['<leader>ott'] = { 'toggle_tool_output',                                desc = 'Toggle tool output' },
						-- ['<leader>otm'] = { 'toggle_max_messages',                               desc = 'Toggle max messages' },
						-- ['<leader>o/']  = { 'quick_chat',                   mode = { 'n', 'x' }, desc = 'Quick chat with current context' },
						-- ['<leader>oDu'] = { 'copy_server_url',                                   desc = 'Copy server url' },
					},
					output_window = {
						["<esc>"] = false,
						["gg"] = {
							"first_message",
							desc = "Load history and go to the first message",
						},
						-- ['<esc>']       = { 'close',                                             desc = 'Close Opencode windows' },
						["<C-c>"] = {
							"cancel",
							desc = "Cancel running request",
						},
						["<tab>"] = { "next_message", desc = "Go to next message" },
						["<s-tab>"] = {
							"prev_message",
							desc = "Go to previous message",
						},
						[")"] = {
							"next_user_message",
							desc = "Go to next user message",
						},
						["("] = {
							"prev_user_message",
							desc = "Go to previous user message",
						},
						["[["] = {
							"toggle_pane",
							mode = { "n" },
							desc = "Toggle input/output panes",
						},
						["]]"] = false,
						["i"] = { "focus_input", desc = "Focus input window" },
						["gr"] = {
							"references",
							desc = "Browse code references",
						},
						["gf"] = {
							"jump_to_file",
							desc = "Jump to file at cursor",
						},
						-- ['<CR>']        = { 'jump_to_target_at_cursor',                          desc = 'Jump to target at cursor' },
						["<CR>"] = false,
						["gd"] = {
							"jump_to_target_at_cursor",
							desc = "Jump to target at cursor",
						},
						["<M-i>"] = {
							"toggle_input",
							mode = { "n" },
							desc = "Toggle input window",
						},
						["<D-i>"] = {
							"toggle_input",
							mode = { "n" },
							desc = "Toggle input window",
						},
						["<M-r>"] = {
							"cycle_variant",
							mode = { "n" },
							desc = "Cycle model variants",
						},
						["<D-r>"] = {
							"cycle_variant",
							mode = { "n" },
							desc = "Cycle model variants",
						},
						["<C-p>"] = {
							"navigate_session_tree",
							{ "child", "picker" },
							desc = "Select child session",
						},
						["<C-n>"] = {
							"navigate_session_tree",
							{ "parent" },
							desc = "Go to parent session",
						},
						-- ['<leader>oB']  = { 'navigate_session_tree', { 'sibling', 'picker' },   desc = 'Select sibling session' },
						["<leader>oB"] = false,
						["<leader>oD"] = {
							"debug_message",
							desc = "Open raw message debug view",
						},
						["<leader>oO"] = {
							"debug_output",
							desc = "Open raw output debug view",
						},
						["<leader>oDs"] = {
							"debug_session",
							desc = "Open raw session debug view",
						},

						["<leader>oS"] = false,
						["<leader>oP"] = false,

						["<leader>oz"] = { "toggle_zoom", desc = "Toggle zoom" },
						["<leader>ov"] = {
							"paste_image",
							desc = "Paste image from clipboard",
						},
						["<leader>od"] = {
							"diff_open",
							desc = "Open diff view",
						},
						["<leader>o]"] = { "diff_next", desc = "Next diff" },
						["<leader>o["] = { "diff_prev", desc = "Previous diff" },
						["<leader>oc"] = {
							"diff_close",
							desc = "Close diff view",
						},
						["<leader>ora"] = {
							"diff_revert_all_last_prompt",
							desc = "Revert all (last prompt)",
						},
						["<leader>ort"] = {
							"diff_revert_this_last_prompt",
							desc = "Revert this (last prompt)",
						},
						["<leader>orA"] = {
							"diff_revert_all",
							desc = "Revert all changes",
						},
						["<leader>orT"] = {
							"diff_revert_this",
							desc = "Revert this change",
						},
						["<leader>orr"] = {
							"diff_restore_snapshot_file",
							desc = "Restore file snapshot",
						},
						["<leader>orR"] = {
							"diff_restore_snapshot_all",
							desc = "Restore all snapshots",
						},
						["<leader>ox"] = {
							"swap_position",
							desc = "Swap window position",
						},
						["<leader>otr"] = {
							"toggle_reasoning_output",
							desc = "Toggle reasoning output",
						},
						["<leader>ott"] = {
							"toggle_tool_output",
							desc = "Toggle tool output",
						},
						["<leader>otm"] = {
							"toggle_max_messages",
							desc = "Toggle max messages",
						},
						["<leader>oDu"] = {
							"copy_server_url",
							desc = "Copy server url",
						},
						["<C-b>"] = {
							function()
								local buf = vim.api.nvim_get_current_buf()
								local cursor = vim.api.nvim_win_get_cursor(0)
								local row = cursor[1] - 1
								local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)

								local in_block = false
								local block_start = nil
								local is_gitcommit = false

								for i, line in ipairs(lines) do
									local line_idx = i - 1
									if line:match("^```") then
										if not in_block then
											in_block = true
											block_start = line_idx
											is_gitcommit = line:match("^```gitcommit") ~= nil
										else
											in_block = false
											if row > block_start and row < line_idx and is_gitcommit then
												local content = {}
												for j = block_start + 1, line_idx - 1 do
													table.insert(content, lines[j + 1])
												end
												local text = table.concat(content, "\n")

												-- Prefer an open commit message buffer over the previous window
												local current_tab = vim.api.nvim_get_current_tabpage()
												local commit_win = nil
												for _, win in ipairs(vim.api.nvim_list_wins()) do
													local win_ft = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
													if win_ft == "gitcommit" then
														commit_win = win
														if vim.api.nvim_win_get_tabpage(win) == current_tab then
															break
														end
													end
												end

												if commit_win and vim.fn.win_gotoid(commit_win) == 1 then
													vim.api.nvim_paste(text, true, -1)
													return
												end

												local current_win = vim.api.nvim_get_current_win()
												local wins = vim.api.nvim_list_wins()
												local prev_win = nil
												for idx, win in ipairs(wins) do
													if win == current_win and idx > 1 then
														prev_win = wins[idx - 1]
														break
													end
												end

												if prev_win then
													vim.api.nvim_set_current_win(prev_win)
													vim.api.nvim_paste(text, true, -1)
												else
													vim.notify("No previous window found", vim.log.levels.WARN)
												end
												return
											end
										end
									end
								end
							end,
							mode = { "n", "i" },
						},
					},
					input_window = {
						["<cr>"] = {
							"submit_input_prompt",
							mode = { "n" },
							desc = "Submit prompt",
						},
						["<C-s>"] = {
							"submit_input_prompt",
							mode = { "i" },
							desc = "Submit prompt",
						},
						-- ["<S-cr>"] = {
						-- 	"submit_input_prompt",
						-- 	mode = { "n", "i" },
						-- 	desc = "Submit prompt",
						-- },
						["<S-cr>"] = false,
						-- ['<esc>']       = { 'close',                                             desc = 'Close Opencode windows',       defer_to_completion = true },
						["<esc>"] = false,
						["<C-c>"] = {
							"cancel",
							desc = "Cancel running request",
							defer_to_completion = true,
						},
						["<C-y>"] = {
							"diff_open",
							mode = { "n" },
							desc = "Open diff view",
						},
						["~"] = false,
						-- ["~"] = {
						-- 	"mention_file",
						-- 	mode = "i",
						-- 	desc = "Mention file in context",
						-- },
						["@"] = {
							"mention",
							mode = "i",
							desc = "Open mention picker",
						},
						["/"] = {
							"slash_commands",
							mode = "i",
							desc = "Open slash commands picker",
						},
						["gf"] = {
							"jump_to_file",
							desc = "Jump to file at cursor",
						},
						["<C-e>"] = {
							"context_items",
							mode = "n",
							desc = "Open context items picker",
						},
						["#"] = {
							"context_items",
							mode = "i",
							desc = "Open context items picker",
						},
						["<M-v>"] = {
							"paste_image",
							mode = { "i", "n" },
							desc = "Paste image from clipboard",
						},
						["<D-v>"] = {
							"paste_image",
							mode = { "i", "n" },
							desc = "Paste image from clipboard",
						},
						["<leader>ov"] = {
							"paste_image",
							mode = { "n" },
              nowait = true,
							desc = "Paste image from clipboard",
						},
						["<tab>"] = {
							"switch_mode",
							mode = { "n" },
							desc = "Toggle input/output panes",
							defer_to_completion = true,
						},
						["[["] = {
							"toggle_pane",
							mode = { "n" },
							desc = "Toggle input/output panes",
							defer_to_completion = true,
						},
						-- ['<M-y>']       = { 'switch_mode',                  mode = { 'n', 'i' }, desc = 'Switch agent mode'                                        },
						["<up>"] = {
							"prev_prompt_history",
							mode = { "n", "i" },
							desc = "Previous prompt history item",
							defer_to_completion = true,
						},
						["<down>"] = {
							"next_prompt_history",
							mode = { "n", "i" },
							desc = "Next prompt history item",
							defer_to_completion = true,
						},
						-- ['<M-m>']       = { 'switch_mode',                  mode = { 'n', 'i' }, desc = 'Switch agent mode'                                        },
						["<M-m>"] = {
							"toggle",
							mode = { "n", "i" },
							desc = "Toggle",
						},
						["<D-m>"] = {
							"toggle",
							mode = { "n", "i" },
							desc = "Toggle",
						},
						["<M-r>"] = {
							"cycle_variant",
							mode = { "n", "i" },
							desc = "Cycle model variants",
						},
						["<D-r>"] = {
							"cycle_variant",
							mode = { "n", "i" },
							desc = "Cycle model variants",
						},
						["<M-i>"] = {
							"toggle_input",
							mode = { "n", "i" },
							desc = "Toggle input window",
						},
						["<D-i>"] = {
							"toggle_input",
							mode = { "n", "i" },
							desc = "Toggle input window",
						},
						-- ['gr']          = { 'references',                                        desc = 'Browse code references'                                   },
						["gr"] = false,
						["<C-n>"] = {
							"navigate_session_tree",
							{ "child", "picker" },
							desc = "Select child session",
						},
						["<C-p>"] = {
							"navigate_session_tree",
							{ "parent", "picker" },
							desc = "Go to parent session",
						},
						["<leader>oS"] = false,
						["<leader>oP"] = false,
						["<leader>oB"] = false,
						["<leader>oD"] = {
							"debug_message",
							desc = "Open raw message debug view",
						},
						["<leader>oO"] = {
							"debug_output",
							desc = "Open raw output debug view",
						},
						["<leader>oDs"] = {
							"debug_session",
							desc = "Open raw session debug view",
						},
					},
					session_picker = {
						rename_session = { "<C-r>" }, -- Rename selected session in the session picker
						delete_session = { "<C-x>" }, -- Delete selected session in the session picker
						new_session = { "<C-s>" }, -- Create and switch to a new session in the session picker
					},
					timeline_picker = {
						undo = { "<C-u>", mode = { "i", "n" } }, -- Undo to selected message in timeline picker
						fork = { "<C-f>", mode = { "i", "n" } }, -- Fork from selected message in timeline picker
					},
					history_picker = {
						delete_entry = { "<C-d>", mode = { "i", "n" } }, -- Delete selected entry in the history picker
						clear_all = { "<C-x>", mode = { "i", "n" } }, -- Clear all entries in the history picker
					},
					model_picker = {
						toggle_favorite = { "<C-f>", mode = { "i", "n" } },
					},
					mcp_picker = {
						toggle_connection = { "<C-t>", mode = { "i", "n" } }, -- Toggle MCP server connection in the MCP picker
					},
					permission = {
						accept = "a",
						accept_all = "A",
						deny = "D",
					},
				},
				context = {
					enabled = true,
					cursor_data = {
						enabled = false,
						context_lines = 5, -- Number of lines before and after cursor to include in context
					},
					diagnostics = {
						enabled = false,
						info = false,
						warning = true,
						error = true,
						only_closest = true, -- Only diagnostics for cursor/selection; disable to include the whole buffer
					},
					current_file = {
						enabled = false,
						show_full_path = true,
					},
					files = {
						enabled = false,
						show_full_path = true,
					},
					selection = {
						enabled = false,
					},
					review_comments = {
						enabled = true,
					},
					agents = {
						enabled = true,
					},
					buffer = {
						enabled = false, -- Disable entire buffer context by default, only used in quick chat
					},
					git_diff = {
						enabled = false,
					},
				},
				ui = {
					enable_treesitter_markdown = true, -- Use Treesitter for markdown rendering in the output window (default: true)
					position = "right", -- 'right' (default), 'left' or 'current'. Position of the UI split. 'current' uses the current window for the output.
					float = {
						width = 0.45,
						height = 1,
						row = nil,
						col = 100,
						border = "rounded",
						gap = 4,
						zindex = 40,
						opts = {
							winblend = 0,
						},
					},
					input_position = "bottom", -- 'bottom' (default) or 'top'. Position of the input window
					window_width = 0.45, -- Width as percentage of editor width
					zoom_width = 0.9, -- Zoom width as percentage of editor width
					display_model = true, -- Display model name on top winbar
					display_context_size = true, -- Display context size in the footer
					display_cost = true, -- Display cost in the footer
					-- window_highlight = 'Normal:OpencodeBackground,FloatBorder:OpencodeBorder', -- Highlight group for the opencode window
					persist_state = true, -- Keep buffers when toggling/closing UI so window state restores quickly
					output = {
						win_options = {
							cursorline = true,
							number = false,
							relativenumber = false,
						},
						-- rendering = {
						-- 	markdown_debounce_ms = 250,
						-- 	on_data_rendered = nil,
						-- 	event_throttle_ms = 40,
						-- 	event_collapsing = true,
						-- },
						tools = {
							show_output = true,
							show_reasoning_output = false,
							use_folds = false,
						},
						always_scroll_to_bottom = false,
					},
					questions = {
						use_vim_ui_select = false, -- If true, render questions with vim.ui.select instead of in the output buffer
					},
					input = {
						min_height = 0.20, -- min height of prompt input as percentage of window height
						max_height = 0.25, -- max height of prompt input as percentage of window height
						win_options = {
							signcolumn = "no",
							cursorline = true,
							number = true,
							relativenumber = false,
							foldcolumn = "0",
						},
						text = {
							wrap = true, -- Wraps text inside input window
						},
						-- Auto-hide input window when prompt is submitted or focus switches to output window
						auto_hide = false,
					},
				},
			})
		end,
    keys = {
      {
        "<leader>od",
        function()
          require("opencode.api").diff_open()
        end,
      },
      {
        "<leader>oF",
        require("jg.core.utils").opencode_snapshot_picker,
        desc = "pick and diff against a snapshot",
      },
      {
        mode = { "n" },
        "<leader>ci",
        function()
          local prompt = "Write a Conventional Commits message for the current staged "
          .. "changes: title under 50 chars, body wrapped at 72. Reply with ONLY a "
          .. "gitcommit block, opening fence alone on its line, message starting "
          .. "on the next line:\n"
          .. "```gitcommit\n"
          .. "feat(scope): short title\n\n"
          .. "Body wrapped at 72 characters.\n"
          .. "```"
          local window_state = require("opencode.api").get_window_state()
          if window_state.status ~= "visible" then
            require("opencode.api").toggle()
          end
          require("opencode.context").clear_files()
          require("opencode.context").clear_selections()
          require("opencode.api").run(prompt, {
            context = {
              current_file = { enabled = false },
              selection = { enabled = false },
              diagnostics = { enabled = false },
              cursor_data = { enabled = false },
              buffer = { enabled = false },
              git_diff = { enabled = false },
            },
          })
        end,
        desc = "Opencode - Generate commit message from staged changes",
      },
      {
        mode = { "v" },
        "<leader>oa",
        function()
          local buf = vim.api.nvim_get_current_buf()
          local path = vim.fn.expand("%:p")
          if path == "" then
            path = vim.api.nvim_buf_get_name(buf)
          end
          if path == "" then
            path = "[No Name]"
          end

          -- Escape spaces so |gF| can resolve paths that contain
          -- them: ":h gf" reduces an escaped space "\ " to one space.
          local ref_path = path:gsub(" ", "\\ ")

          -- Grab the selection while visual mode is still active;
          -- '< / '> marks are not set yet at this point.
          local ok, region = pcall(vim.fn.getregion, vim.fn.getpos("v"), vim.fn.getpos("."), {
            type = vim.fn.mode(),
          })
          local code
          if ok and region then
            code = table.concat(region, "\n")
          else
            local s, e = vim.fn.line("v"), vim.fn.line(".")
            if s > e then
              s, e = e, s
            end
            code = table.concat(vim.api.nvim_buf_get_lines(buf, s - 1, e, false), "\n")
          end

          -- First line of the selection, for the file:line:col
          -- reference that |gF| understands.
          local sel_line = math.min(vim.fn.getpos("v")[2], vim.fn.getpos(".")[2])

          -- Drop leading blank lines / trailing whitespace so the
          -- block doesn't gain a stray empty line.
          code = code:gsub("^%s*\r?\n", ""):gsub("%s+$", "")

          -- Fence longer than any backtick run inside the snippet so
          -- the markdown block can never close early.
          local ticks = 3
          code:gsub("(`+)", function(run)
            ticks = math.max(ticks, #run + 1)
          end)
          local fence = string.rep("`", ticks)

          -- Trailing newline so the cursor lands on a fresh line after
          -- the closing fence.
          local text = string.format(
            "Here is some code from %s:%d:1\n\n%s%s\n%s\n%s\n",
            ref_path,
            sel_line,
            fence,
            vim.bo[buf].filetype or "",
            code,
            fence
          )

          -- Mount/focus the opencode input, then append the snippet.
          -- start_insert = false keeps us in normal mode.
          local Promise = require("opencode.promise")
          local session_runtime = require("opencode.services.session_runtime")
          local input_window = require("opencode.ui.input_window")

          Promise.async(function()
            session_runtime.open({ new_session = false, focus = "input", start_insert = false }):await()
            input_window._append_to_input(text)
          end)()
        end,
        desc = "Opencode - Add file path + selection as a code block",
      },
      {
        mode = { "n", "v", "t" },
        "<M-m>",
        function()
          require("opencode.api").toggle()
        end,
      },
      {
        mode = { "n", "v", "t" },
        "<D-m>",
        function()
          require("opencode.api").toggle()
        end,
      },
    },
		dependencies = {
      "nvim-telescope/telescope.nvim",
			"https://github.com/barrettruth/diffs.nvim",
			"nvim-lua/plenary.nvim",
			"MeanderingProgrammer/render-markdown.nvim",
			"saghen/blink.cmp",
			"folke/snacks.nvim",
		},
	},
}
