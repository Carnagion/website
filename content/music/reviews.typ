#import "../index.typ": slug, stringify, webpage
#import "../blog.typ" as blog

#set document(title: [Music Reviews])

#show: webpage

Welcome to my music journal. Unlike my #link("/blog")[main blog], which is reserved for long-form writings, I primarily use this space to talk about and review the music I come across.

I mainly listen to prog metal, technical death metal, power metal, and some pop punk, so most of my reviews here focus on works in those genres. That said, I occasionally get non-metal music recommendations from people I know, in which case I might review them too.

= Ranking

#let tiers = ("s", "a", "b", "c", "d", "f").map(tier => (tier, strong(upper(tier)))).to-dict()

I rate the music I listen to using the letter-based ranking system commonly used in #link("https://en.wikipedia.org/wiki/Tier_list")[tier lists], with #tiers.s being the highest tier indicating an exceptionally good piece of work that ends up as one of my favourites, and #tiers.f indicating the musical equivalent of stepping on poo barefoot.

= Reviews

All my reviews are available as an #link("/music/reviews/atom.xml")[Atom feed].

#let coverart(album: auto, artist: auto) = html.img(
    src: "/assets/images/reviews/" + slug(stringify[#album #artist]) + ".png",
    title: stringify[Cover art for #album by #artist.],
    alt: stringify[Cover art for #album by #artist.],
    class: "coverart",
)

#let review(
    album: auto,
    artist: auto,
    rating: tiers.s,
    status: "draft",
    content,
) = {
    set document(
        title: [Reviewing #emph(album) by #artist],
        description: blog.display-status(status),
    )

    // Like in the blog, we attach metadata so that we can automatically query all reviews and link to them
    context [#metadata((
        // NOTE: We ensure that review filenames are always slugs of their artist and album names. Additionally, Typst will
        //       error if this is not the case, as we use the path when linking to reviews below.
        path: "music/reviews/" + slug(stringify[#album #artist]) + ".html",
        title: document.title,
        album: album,
        artist: artist,
        rating: rating,
        status: status,
    )) <review>]

    webpage({
        coverart(album: album, artist: artist)
        html.p(class: ("subtitle", "center"))[Rating: #rating]

        content
    })
}

#html.ol(class: ("posts", "reviews"), context {
    let reviews = query(<review>)
        .map(meta => meta.value)
        .filter(post => post.status != "draft")
        .sorted(key: post => (post.status.published, post.album, post.artist))
        .rev()
    for review in reviews {
        let published = review.status.published
        html.li(class: "center")[
            #coverart(album: review.album, artist: review.artist)

            == #link(label(review.path))[#emph(review.album) #sym.dot.c #review.artist]

            #html.p(class: "subtitle")[
                #html.time(
                    class: "published-at",
                    datetime: published,
                    published.display("[day padding:none] [month repr:long] [year]"),
                )
                *#sym.dot.c*
                Rating: #review.rating
            ]
        ]
    }
})
