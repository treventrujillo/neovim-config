local lackluster = require("lackluster")

local color = lackluster.color -- blue, green, red, orange, black, lack, luster, gray1-9

lackluster.setup({

  tweak_syntax = {
    string = color.green,
    string_escape = color.green,
    comment = color.gray4,
    builtin = "default",
    type = color.orange,
    keyword = color.gray6,
    keyword_return = "default",
    keyword_exception = "default",
  },

  tweak_background = {
    normal = color.gray2,
    telescope = "default",
    menu = "default", -- nvim_cmp
    popup = "default", -- lazy, whichkey
  },
})

