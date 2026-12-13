CONTENT := "content"
ASSETS := "assets"
FEEDS := "feeds"
TARGET := ".html"

build target=TARGET content=CONTENT assets=ASSETS feeds=FEEDS: (clean target)
    content=$(find {{ quote(content) }} -type f -name "*.typ" | sort | sed 's/.*/"&"/' | paste -sd, ); \
    assets=$(find {{ quote(assets) }} -type f | sort | sed 's/.*/"&"/' | paste -sd, ); \
    feeds=$(find {{ quote(feeds) }} -type f -name "*.typ" | sort | sed 's/.*/"&"/' | paste -sd, ); \
    typst compile main.typ {{ quote(target) }} \
        --format bundle \
        --input "content=[$content]" \
        --input "assets=[$assets]" \
        --input "feeds=[$feeds]" \
        --features bundle,html;

clean target=TARGET:
    rm -rf {{ quote(target) }};
