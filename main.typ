#let components(path) = path.split(regex("[/\\\\]"))

// Render all documents and include them in the same structure but with the base content directory stripped out
#let content = json(bytes(sys.inputs.at("content", default: "[]")))
#for src in content {
    let dst = components(src).slice(1).join("/").replace(regex("\\.typ$"), ".html")
    [#document(dst, include src) #label(dst)]
}

// Include all asset files as-is
#let assets = json(bytes(sys.inputs.at("assets", default: "[]")))
#for src in assets {
    let dst = src // NOTE: No need to strip the base since the assets directory is meant to be bundled as-is unlike content
    [#asset(dst, read(src, encoding: none)) #label(dst)]
}

// Render all feeds
#let feeds = json(bytes(sys.inputs.at("feeds", default: "[]")))
#for src in feeds {
    import src: feed
    let dst = components(src).slice(1).join("/").replace(regex("\\.typ$"), ".xml")
    // NOTE: Feeds need to be included as XML documents, which means we need to use `#asset`. However, `#asset` only
    //       accepts raw bytes or `str`, so we need to expose the generated feed as a variable from the Typst file.
    //       And since feeds may use `#query` or other contextual functions to automatically find entries, this exposed
    //       value must be a function that we can call here to obtain the actual generated feed.
    context [#asset(dst, feed()) #label(dst)]
}
