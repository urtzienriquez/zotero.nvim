-- The citation the library inserts where you were: in that file's syntax.
local items = require("zotero.ui.items")

local function buf_of(ft)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].filetype = ft
  return buf
end

describe("insert_citation's format", function()
  it("is \\cite{} in TeX, Rnoweb and jnoweb, @key in Markdown (without citeref)", function()
    package.loaded["citeref.parse"] = nil
    for _, ft in ipairs({ "tex", "rnoweb", "jnoweb", "plaintex" }) do
      assert.equals("\\cite{a,b}", items.format_citation({ "a", "b" }, buf_of(ft)), ft)
    end
    for _, ft in ipairs({ "rmd", "markdown", "quarto" }) do
      assert.equals("@a; @b", items.format_citation({ "a", "b" }, buf_of(ft)), ft)
    end
  end)

  it("follows citeref when installed: its default LaTeX command, its Markdown format", function()
    package.loaded["citeref.parse"] = {
      is_latex = function(ft) return ft == "rnoweb" end,
      format_citation = function(keys) return "[@" .. table.concat(keys, "; @") .. "]" end,
    }
    package.loaded["citeref.config"] = { get = function() return { default_latex_format = "parencite" } end }
    assert.equals("\\parencite{a}", items.format_citation({ "a" }, buf_of("rnoweb")))
    assert.equals("[@a; @b]", items.format_citation({ "a", "b" }, buf_of("rmd")))
    package.loaded["citeref.parse"], package.loaded["citeref.config"] = nil, nil
  end)
end)
