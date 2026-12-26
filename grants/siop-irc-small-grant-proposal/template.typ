#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  // Truncate the running title at a full Latin word; CJK grapheme boundaries remain valid.
  let short-word(v, n, suffix: "") = {
    let c = v.clusters()
    if c.len() <= n { return v }
    let word = regex("[\\p{Latin}\\p{N}\\p{M}]")
    let k = calc.max(0, n)
    let boundary = k
    if k > 0 and c.at(k - 1).match(word) != none and c.at(k).match(word) != none {
      while k > 0 and c.at(k - 1).match(word) != none { k -= 1 }
    }
    while k > 0 and c.at(k - 1).match(regex("^\\s$")) != none { k -= 1 }
    if k == 0 {
      // An overlong initial token is omitted rather than split.
      let rest = c.slice(boundary).join("").replace(regex("^\\S+\\s*"), "")
      if rest != "" and rest != v { short-word(rest, n, suffix: suffix) } else { "" }
    } else { c.slice(0, k).join("") + suffix }
  }

  show: oni-academic-defaults
  let field(k, fallback: "") = meta.at(k, default: fallback)
  let content(k) = slots.at(k, default: [])
  let has(k) = content(k) not in ([], none)
  let blind = field("is_blind", fallback: false)
  let team = if blind { () } else { field("authors", fallback: ()) }
  let title = field("title")
  let font = latin-serif
  let running = field("running_head")
  let run = upper(if running == "" { title } else { running }).clusters()
  let short = short-word(run.join(""), 50)
  let names(a) = a.at("affiliation_list", default: ()).map(u => {
    let en = u.at("name_en", default: "")
    if en not in ("", none) { en } else { u.at("name", default: "") }
  }).filter(x => x not in ("", none)).dedup()
  let units = team.map(names).flatten().dedup()
  set document(title: title, author: team.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, header-ascent: 0.5in, footer: none, header: context {
    set text(font: font, size: 12pt)
    grid(columns: (1fr, auto), column-gutter: 1em, short, counter(page).display("1"))
  })
  set text(font: font, lang: "en", size: 12pt, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, leading: 12pt, spacing: 12pt, first-line-indent: (amount: 0.5in, all: true))
  set heading(numbering: none)
  show ref: it => {
   if it.element != none and it.element.func() == heading and it.element.numbering == none { link(it.target, it.element.body) }
   else { it }
 }
 show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)): set par(first-line-indent: 0pt)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)): set block(sticky: true, above: 12pt, below: 12pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set align(left)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level:4):hd=>[#strong[#hd.body.]#h(.3em)]
  show heading.where(level:5):hd=>[#strong(emph[#hd.body.])#h(.3em)]
  show table: set par(first-line-indent: 0pt)
  set table(align: left + top)
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: image): it => context {
    let gap = text.size + par.leading
    if it.placement == none { block(above: gap, below: gap, it) }
    else { set place(clearance: calc.max(gap.to-absolute(), place.clearance.to-absolute())); it }
  }
  show figure.caption: it => context {
    if it.kind in (table, image) {
      block(sticky: it.kind == table, width: 100%, above: 12pt, below: 12pt, {
        set align(left)
        set par(first-line-indent: 0pt, leading: 12pt)
        strong[#it.supplement #it.counter.display(it.numbering)]
        linebreak()
        emph(it.body)
      })
    } else { it }
  }
  v(72pt)
  {
    set align(center)
    set par(first-line-indent: 0pt)
    strong(title)
    if team.len() > 0 {
      v(24pt)
      team.map(a => {
        let indexes = names(a).map(u => str(units.position(x => x == u) + 1))
        if units.len() > 1 and indexes.len() > 0 { [#a.name#super(indexes.join(","))] } else { a.name }
      }).join([, ], last: if team.len() > 2 { [, and ] } else { [ and ] })
      for (i, unit) in units.enumerate() {
        parbreak()
        if units.len() > 1 { super(str(i + 1)); h(.2em) }
        unit
      }
    }
  }
  if not blind and has("author-note") {
    v(48pt)
    heading[Author Note]
    content("author-note")
  }
  pagebreak(weak: true)
  if has("abstract") {
    heading[Abstract]
    { set par(first-line-indent: 0pt); content("abstract") }
    let keywords = field("keywords_list", fallback: ())
    if keywords.len() > 0 { parbreak(); [#emph[Keywords:] #keywords.join(", ")] }
    pagebreak(weak: true)
  }
  heading(title)
  if has("background") { oni-run-in-headings(content("background")) }
  let section(t, k) = if has(k) { heading(t); oni-run-in-headings(content(k)) }
  section([Method], "body")
  section([Implications for Research and Practice], "implications")
  section([Project Plan], "project-plan")
  section([Deliverables], "deliverables")
  section([Budget Justification], "budget-justification")
  if has("bibliography") and (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    pagebreak(weak: true)
    heading[References]
    render-bib(content("bibliography"), size: 12pt, leading: 12pt, entry-spacing: 12pt, hanging-indent: 0.5in)
  }
  if has("appendix") {
    let a = content("appendix")
    let parts = if a.func() == [].func() { a.children } else { (a,) }
    let top(x) = x.func() == heading and x.fields().at("level", default:x.fields().at("depth", default:1)) == 1
    let count = parts.filter(top).len()
    pagebreak(weak: true)
    let ac = counter("siop-appendix")
    let number(n) = numbering("A1", calc.max(1,ac.get().first()),n)
    let restart() = {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    restart()
    set figure(numbering:number)
    set math.equation(numbering:n=>[(#number(n))])
    if count == 0 {
      heading[Appendix]
      oni-run-in-headings(a)
    } else {
      show heading.where(level:1): h => {
        context if ac.get().first()>0 {pagebreak(weak:true);restart()}
        ac.step()
        let label=if count>1 {[Appendix #context ac.display("A")]} else {[Appendix]}
        block(width:100%,sticky:true,align(center,strong(label)))
        block(width:100%,sticky:true,align(center,strong(h.body)))
      }
      let first=parts.position(top)
      let prefix=parts.slice(0,first)

      parts.at(first)
      prefix.join()
      parts.slice(first+1).join()
    }
  }
}
