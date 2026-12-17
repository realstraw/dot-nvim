return {
  'brianhuster/live-preview.nvim',
  -- Only entry point is :LivePreview (start/close/pick subcommands), so load
  -- on that command. Its VimLeavePre cleanup autocmd registers on first use,
  -- which is fine since there's nothing to close until a preview is started.
  cmd = "LivePreview",
  config = function()
    local markdown_extras = [=[
      <script>
        // Match the first paragraph of each list item before inline parsing removes
        // escapes or splits "[x]**bold**" into separate text and formatting tokens.
        function renderTasks({ tokens, Token }) {
          const lists = [];
          for (const [i, item] of tokens.entries()) {
            if (item.type === 'bullet_list_open' || item.type === 'ordered_list_open') {
              lists[item.level] = item;
            }
            if (item.type !== 'list_item_open' || tokens[i + 1].type !== 'paragraph_open') continue;
            const inline = tokens[i + 2];
            const task = inline.content.match(/^\[([ xX])\](?=\s|$)/);
            if (!task) continue;

            // LivePreview's stylesheet hides the bullet and aligns the checkbox.
            lists[item.level - 1].attrSet('class', 'contains-task-list');
            item.attrJoin('class', 'task-list-item');
            inline.content = inline.content.slice(task[0].length);
            const checkbox = new Token('html_inline', '', 0);
            const checked = task[1] === ' ' ? '' : ' checked';
            checkbox.content = '<input class="task-list-item-checkbox" type="checkbox" disabled' + checked + '>';
            inline.children.push(checkbox);
          }
        }

        // Register with the same Markdown-it instance LivePreview uses for every render.
        document.querySelector('script[src$="/markdown/line-numbers.js"]')?.addEventListener('load', () => {
          const injectLines = window.livepreview_injectLinenumbersPlugin;
          window.livepreview_injectLinenumbersPlugin = md => {
            injectLines(md);
            md.core.ruler.before('inline', 'task_lists', renderTasks);
          };
        });

        // LivePreview replaces the contents of .markdown-body on initial render and each edit.
        new MutationObserver(() => {
          // Give headings unique IDs so links like #application-and-preview can jump to them.
          for (const heading of document.querySelectorAll('.markdown-body :is(h1,h2,h3,h4,h5,h6):not([id])')) {
            const slug = heading.textContent.trim().toLowerCase()
              .replace(/[^\p{L}\p{M}\p{N}_\s-]/gu, '').replace(/\s/g, '-');
            if (!slug) continue;
            let id = slug;
            for (let n = 1; document.getElementById(id); n++) id = slug + '-' + n;
            heading.id = id;
          }
        }).observe(document.querySelector('.markdown-body'), { childList: true });
      </script>
    ]=]

    -- Install both hooks before LivePreview's deferred Markdown scripts run.
    local template = require("livepreview.template")
    local md2html = template.md2html
    template.md2html = function(markdown)
      return (md2html(markdown):gsub("</body>", markdown_extras .. "</body>", 1))
    end
  end,
  dependencies = {
    -- You can choose one of the following pickers
    'nvim-telescope/telescope.nvim',
    -- 'ibhagwan/fzf-lua',
    -- 'echasnovski/mini.pick',
		-- 'folke/snacks.nvim',
  },
}
