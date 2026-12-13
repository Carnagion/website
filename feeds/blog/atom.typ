#import "@preview/syndicate:0.1.0": atom

#let feed() = {
    let posts = query(<blogpost>).map(meta => meta.value).filter(post => post.status != "draft")

    let url = "https://carnagion.statichost.page"
    let domain = url.trim(regex("https?://"), at: start)
    let owned-since = datetime(year: 2026, month: 9, day: 19, hour: 10, minute: 45, second: 0)

    atom.feed(
        id: atom.tag-uri(domain, owned-since, "blog/atom"),
        title: "Ramblings",
        link: url + "/blog",
        self-link: url + "/blog/atom.xml",
        authors: (name: "Indraneel Mahendrakumar", uri: url, email: "indraneel.mahendrakumar@gmail.com"),
        language: "en",
        updated: calc.max(
            ..posts.map(post => post.status.published),
            ..posts.map(post => post.status.at("updated", default: none)).filter(t => t != none),
        ),
        entries: posts.map(post => atom.entry(
            post.title,
            id: atom.tag-uri(domain, post.status.published, post.path.trim(".html")),
            link: url + "/" + post.path,
            published: post.status.published,
            updated: post.status.at("updated", default: auto),
        )),
    )
}
