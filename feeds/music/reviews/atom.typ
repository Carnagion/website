#import "@preview/syndicate:0.1.0": atom

#let feed() = {
    let reviews = query(<review>).map(meta => meta.value).filter(review => review.status != "draft")

    let url = "https://carnagion.statichost.page"
    let domain = url.trim(regex("https?://"), at: start)
    let owned-since = datetime(year: 2026, month: 9, day: 19, hour: 10, minute: 45, second: 0)

    atom.feed(
        id: atom.tag-uri(domain, owned-since, "music/reviews/atom"),
        title: "Music Reviews",
        link: url + "/music/reviews",
        self-link: url + "/music/reviews/atom.xml",
        authors: (name: "Indraneel Mahendrakumar", uri: url, email: "indraneel.mahendrakumar@gmail.com"),
        language: "en",
        updated: calc.max(
            ..reviews.map(review => review.status.published),
            ..reviews.map(review => review.status.at("updated", default: none)).filter(t => t != none),
        ),
        entries: reviews.map(review => atom.entry(
            review.title,
            id: atom.tag-uri(domain, review.status.published, review.path.trim(".html")),
            link: url + "/" + review.path,
            published: review.status.published,
            updated: review.status.at("updated", default: auto),
        )),
    )
}
