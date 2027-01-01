return {
	"codethread/qmk.nvim",
	lazy = false,
	config = function()
		local qmk = require("qmk")
		local queries = require("qmk.parse.qmk.queries")
		local visitor = require("qmk.parse.visitor").visitor
		local parse_query = require("qmk.parse.visitor").parse_query
		local qmk_parse = require("qmk.parse")

		---Monkey-patch: the plugin's declaration query matches any triple-nested
		---array ([][][]), so it also matches `encoder_map`, causing E02 "Found
		---more than one keymap declaration". Constrain it to only match arrays
		---named `keymaps`.
		---
		---The `#eq?` predicate needs the source string to resolve node text, but
		---`declaration_visitor` is called without `content`. We wrap the parser
		---to capture `content` in a closure variable so the visitor can pass it
		---to `iter_captures`.
		local current_content

		local original_parser = qmk_parse.qmk
		qmk_parse.qmk = function(content, options)
			current_content = content
			local r1, r2 = original_parser(content, options)
			current_content = nil
			return r1, r2
		end

		queries.declaration_visitor = function(root, visitors)
			local q = parse_query(
				"c",
				[[
(init_declarator
    declarator: (array_declarator
        declarator: (array_declarator
            declarator: (array_declarator
                declarator: (identifier) @decl_id
                (#eq? @decl_id "keymaps"))))
    value: (initializer_list) @declaration)
]]
			)
			visitor(q, root, visitors, current_content)
		end

		qmk.setup({
			name = "LAYOUT",
			layout = {
				"x x x x x x _ _ x x x x x x",
				"x x x x x x _ _ x x x x x x",
				"x x x x x x _ _ x x x x x x",
				"x x x x x x _ _ x x x x x x",
				"_ _ x x x x x x x x x x _ _",
				"_ _ _ _ _ _ x _ x _ _ _ _ _",
			},
			comment_preview = {
				position = "top",
			},
		})
	end,
}
