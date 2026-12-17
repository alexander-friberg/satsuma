pragma Singleton

import QtQuick
import Quickshell

// Installed apps for the launcher (context-launcher.md: results from installed
// .desktop files, fuzzy-matched on name, then description / category). Data only:
// no visuals.
Singleton {
    id: root

    // Visible apps: { id, name, category, glyph, icon, keywords, description }.
    // `glyph` is a Lucide icon in assets/icons for the result row; `icon` is the
    // entry's own (freedesktop) icon name.
    readonly property var entryModel: DesktopEntries.applications
    readonly property var apps: root.entryModel.values
        .filter(e => !e.noDisplay && e.name !== "")
        .map(e => root.appOf(e))
        .sort((a, b) => a.name.localeCompare(b.name))

    // Main categories (freedesktop menu spec) → label and glyph.
    readonly property var mainCategories: [
        ["WebBrowser", "Internet", "globe"],
        ["TerminalEmulator", "Terminal", "terminal"],
        ["FileManager", "Files", "folder"],
        ["Settings", "Settings", "settings"],
        ["AudioVideo", "Multimedia", "music"],
        ["Audio", "Multimedia", "music"],
        ["Video", "Multimedia", "music"],
        ["Network", "Internet", "globe"],
        ["Development", "Development", "terminal"],
        ["Office", "Office", "folder"],
        ["Graphics", "Graphics", "square"],
        ["Game", "Games", "square"],
        ["Education", "Education", "square"],
        ["Science", "Science", "square"],
        ["System", "System", "settings"],
        ["Utility", "Utilities", "square"]
    ]

    // Pure, for tests: anything with id, name, genericName, comment, categories,
    // keywords, icon.
    function appOf(e: var): var {
        const cats = e.categories ?? [];
        const main = root.mainCategories.find(m => cats.includes(m[0]));
        return {
            id: e.id,
            name: e.name,
            category: main ? main[1] : (e.genericName || "Application"),
            // The launcher's "kind" column (v2 spec §8): the generic name, else the
            // category.
            kind: e.genericName || (main ? main[1] : "Application"),
            glyph: main ? main[2] : "square",
            icon: e.icon ?? "",
            keywords: [e.genericName ?? "", ...(e.keywords ?? []), ...cats].join(" ").toLowerCase(),
            description: (e.comment ?? "").toLowerCase()
        };
    }

    // How well `query` matches one app; 0 = no match. Name first, then keywords /
    // category, then description. Pure, for tests.
    function score(app: var, query: string): real {
        const q = query.trim().toLowerCase();
        if (q === "")
            return 1;
        const name = app.name.toLowerCase();
        if (name.startsWith(q))
            return 1000 - name.length;
        const words = name.split(/[\s\-_.]+/);
        if (words.some(w => w.startsWith(q)))
            return 800 - name.length;
        if (name.includes(q))
            return 600 - name.length;
        const sub = root.subsequence(name, q);
        if (sub > 0)
            return 400 + sub - name.length;
        if (app.keywords.split(" ").some(w => w.startsWith(q)))
            return 200;
        if (app.keywords.includes(q))
            return 150;
        if (app.description.includes(q))
            return 100;
        return 0;
    }

    // Letters of q in order inside s: higher when they sit closer together and
    // earlier; 0 if not, or if fewer letters match than are skipped.
    function subsequence(s: string, q: string): real {
        let i = 0, first = -1, last = -1;
        for (let k = 0; k < s.length && i < q.length; k++) {
            if (s[k] === q[i]) {
                if (first < 0)
                    first = k;
                last = k;
                i++;
            }
        }
        if (i < q.length)
            return 0;
        // Letters skipped between the first and last match; too many is noise.
        const gaps = last - first + 1 - q.length;
        return gaps >= q.length ? 0 : Math.max(1, 100 - gaps * 10 - first);
    }

    // Matching apps, best first; ties by name. Empty query → all, by name.
    function search(query: string, list: var): var {
        const src = list ?? root.apps;
        return src
            .map(a => ({ app: a, s: root.score(a, query) }))
            .filter(r => r.s > 0)
            .sort((a, b) => (b.s - a.s) || a.app.name.localeCompare(b.app.name))
            .map(r => r.app);
    }

    // An app's display name by desktop entry id ("" when unknown): the arc icons'
    // name tags (#98).
    function nameOf(id: string): string {
        const e = DesktopEntries.byId(id);
        return e ? e.name : "";
    }

    // Start an app, detached from the shell (it keeps running if the shell
    // restarts).
    function launch(id: string): bool {
        const e = DesktopEntries.byId(id);
        if (!e)
            return false;
        e.execute();
        return true;
    }
}
