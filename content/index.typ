// Somewhat hacky helper for converting `content` to `str`, mainly intended for `document.title` and `document.description`.
#let stringify(value) = if type(value) != content {
    none
} else if value.has("text") {
    value.text
} else if value.has("children") {
    value.children.map(stringify).join()
} else if value.has("child") {
    stringify(value.child)
} else if value.has("body") {
    stringify(value.body)
} else if repr(value.func()) == "space" {
    " "
} else {
    none
}

#let slug(text) = lower(text).replace(regex("[^\\w\\d]+"), "-")

#let this() = {
    let n = counter(document).get().last()
    query(document).map(doc => doc.location()).at(n - 1, default: here())
}

#let webpage(content) = {
    set document(author: "Indraneel Mahendrakumar")

    // NOTE: Since queries match across all documents in bundled export, we need to reset the footnote counter
    //       back to 0 for each document so that footnote numbers do not increment globally.
    counter(footnote).update(0)
    show footnote: context {
        let i = str(counter(footnote).get().last())
        super(html.a(id: "footnoteref-" + i, href: "#footnote-" + i, i))
    }

    set raw(tab-size: 4, syntaxes: ("../assets/themes/rust.sublime-syntax",))
    show raw.where(block: true): set raw(theme: "../assets/themes/gruvbox.tmtheme")

    // NOTE: Typst uses full paths when linking to other documents, which means including the `.html` at the end or a `#` fragment at the end if linking to the current page. Both of these are quite unaesthetic, so we simply remove them from generated links here. Doing this via a `show` rule on `#link` is also possible, but that would then render Typst unable to verify that the link destination is actually a valid label.
    show html.elem.where(tag: "a"): it => {
        let href = it.attrs.href
        let attrs = if href.ends-with(".html") {
            it.attrs + (href: href.trim(".html", at: end, repeat: false))
        } else if href.ends-with("#") {
            it.attrs + (href: href.trim("#", at: end, repeat: false))
        } else {
            return it
        }
        html.a(..attrs, it.body)
    }

    show heading: it => {
        // NOTE: Typst turns level 1 headings into `<h2>` and so on. Only `#title()` becomes `<h1>`.
        let tag = "h" + str(it.level + 1)
        let id = slug(stringify(it.body))
        html.elem(tag, attrs: (id: id), {
            html.a(href: "#" + id, class: "anchor")
            it.body
        })
    }

    html.html({
        html.head({
            html.meta(name: "charset", content: "utf-8")
            html.meta(name: "viewport", content: "width=device-width, initial-scale=1.0")
            context {
                html.title(stringify(document.title))
                if document.description != none {
                    html.meta(name: "description", content: stringify(document.description))
                }
                html.meta(name: "author", content: document.author.join(", "))
            }

            let assets = json(bytes(sys.inputs.at("assets", default: "[]")))
            let css = assets.filter(p => p.ends-with(".css"))
            for path in css {
                html.link(href: "/" + path, rel: "stylesheet")
            }
        })

        html.body({
            html.header({
                html.nav[
                    - #link("/")[About]
                    - #link("/blog")[Ramblings]
                    - #link("/music/reviews")[Music Reviews]
                ]

                let radio(label, checked: false) = html.input(
                    type: "radio",
                    name: "theme",
                    id: "theme:" + lower(label),
                    value: lower(label),
                    checked: checked,
                    class: lower(label),
                    aria-label: label,
                )

                // NOTE: Typst exports SVGs included via `#image` as `<img>` nodes rather than inline `<svg>` nodes, so we need to manually render inline SVGs.
                let svg(path) = {
                    let root = xml(path).first()
                    let render(node) = html.elem(
                        node.tag,
                        attrs: node.attrs,
                        node.children.filter(child => type(child) == dictionary).map(render).join(),
                    )
                    render(root)
                }

                // NOTE: This is a pure HTML+CSS light/dark mode toggle copied from https://lyra.horse/blog/2025/08/you-dont-need-js, with a slight modification so that it shows up as a single 3-way toggle instead of 3 separate inputs.
                html.fieldset(class: "theme", {
                    html.legend[Toggle between light and dark mode]

                    radio("auto", checked: true)
                    html.label(svg("icons/sun-moon.svg"), ..("for": "theme:light"), aria-hidden: true)
                    radio("light")
                    html.label(svg("icons/sun.svg"), ..("for": "theme:dark"), aria-hidden: true)
                    radio("dark")
                    html.label(svg("icons/moon.svg"), ..("for": "theme:auto"), aria-hidden: true)
                })
            })

            html.main(html.article({
                html.header({
                    std.title()
                    context if document.description != none {
                        html.p(class: "subtitle", document.description)
                    }
                    divider()
                })

                content

                context {
                    // NOTE: Since queries match across all documents in bundled export, we need to filter out footnotes that do not belong to the current document.
                    let footnotes = query(selector(footnote).within(this()))
                    if footnotes.len() > 0 {
                        divider()
                        html.section(class: "footnotes", html.ol(for (i, f) in footnotes.enumerate() {
                            let i = str(i + 1)
                            let backref = html.a(href: "#footnoteref-" + i, class: "backref", sym.arrow.l.hook)
                            html.li(id: "footnote-" + i, html.p[#f.body #backref])
                        }))
                    }
                }
            }))

            html.footer(html.nav[
                - #link("#top")[Back to top #sym.arrow.t]
                - #link("https://github.com/Carnagion/website")[Code for this website]
            ])
        })
    })
}

#set document(title: [Hello! #emoji.hand.wave])

#show: webpage

I'm Indraneel#footnote[Pronounced #link("https://en.wikipedia.org/wiki/Help:IPA/Hindi_and_Urdu")[ɪndrəniːl].], a programmer, musician, and recent-ish graduate from the #link("https://www.nottingham.ac.uk/")[University of Nottingham]. I currently work as a data engineer in Zürich \u{1f1e8}\u{1f1ed}.

= Contact

In order of preference:

/ Discord: #link("https://discord.com/users/carnagion")[`carnagion`]
/ E-mail: #link("mailto:indraneel.mahendrakumar@gmail.com")[`indraneel.mahendrakumar@gmail.com`]

Other platforms that I frequent but where I almost certainly will not respond to any attempts at communication unless it's about something I've worked on or I already know you:

/ GitHub: #link("https://github.com/Carnagion")[`Carnagion`]
/ Steam: #link("https://steamcommunity.com/id/Carnagion")[`Carnagion`]
