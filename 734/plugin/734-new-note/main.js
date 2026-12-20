const { Plugin } = require("obsidian");

module.exports = class extends Plugin {
	onload() {
		// capture phase: runs before obsidian's own handler, which opens an empty tab.
		this.registerDomEvent(document, "click", (e) => {
			if (this.app.customCss.theme !== "734") return;
			if (!e.target.closest(".mobile-navbar-action-new-tab")) return;
			e.stopPropagation();
			this.app.commands.executeCommandById("file-explorer:new-file");
		}, { capture: true });
	}
};
