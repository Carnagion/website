#import "index.typ": slug, stringify, webpage

#set document(title: [Ramblings])

#show: webpage

Welcome to my blog, where I write about stuff I find interesting as well as the occasional cool thought or Hot Take #sym.trademark that I have.

I try to post semi-regularly. If I haven't posted anything in a while, then I'm probably busy with other stuff, procrastinating on a post that's been sitting as a draft for months, or just out of ideas. Or all of the above.

Part of #link("https://www.catmonad.xyz/writing_group/")[The Writing Gaggle], a small group of bloggers who motivate each other to write more.

= Posts

All my posts are available as an #link("/blog/atom.xml")[Atom feed].

#let display-status(status) = if status == "draft" [Draft] else {
    let published = status.published
    let updated = status.at("updated", default: none)
    let fmt = "[day padding:none] [month repr:long] [year]"

    [Published #html.time(datetime: published, strong(published.display(fmt)))]
    if updated != none [ (updated #html.time(datetime: published, strong(updated.display(fmt))))]
}

#let post(
    status: "draft",
    content,
) = {
    // Attach metadata so that we can automatically query all posts and link to them
    context [#metadata((
        // NOTE: We ensure that blog post filenames are always slugs of their titles. Additionally, Typst will error
        //       if this is not the case, as we use the path when linking to posts below.
        path: "blog/" + slug(stringify(document.title)) + ".html",
        title: document.title,
        description: document.description,
        status: status,
    )) <blogpost>]

    set document(description: display-status(status))

    webpage(content)
}

#html.ol(class: "posts", context {
    let posts = query(<blogpost>)
        .map(meta => meta.value)
        .filter(post => post.status != "draft")
        .sorted(key: post => (post.status.published, post.title))
        .rev()
    for post in posts {
        let published = post.status.published
        html.li[
            == #link(label(post.path), post.title)

            #html.time(
                class: "published-at",
                datetime: published,
                published.display("[day padding:none] [month repr:long] [year]"),
            )
            *#sym.dot.c*
            #post.description
        ]
    }
})
