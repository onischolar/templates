#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let g(k) = meta.at(k, default: "")
  let has(x) = x not in (none, "", [], [ ])
  let mode = meta.at("export_part", default: "Manuscript")
  let named = not meta.is_blind
  let au = if named { meta.authors } else { () }
  let affs = au.map(a => a.at("affiliation", default: "")).filter(has).dedup()
  set document(title: meta.title, author: au.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom + left)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, leading: 8.7pt, spacing: 14.7pt, first-line-indent: 0pt)
  set par.line(numbering: "1", numbering-scope: "document") if mode == "Manuscript" and meta.at("line_numbers", default: true)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 19pt, below: 8.7pt, sticky: true)
  show heading.where(level: 1): h => upper(h)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  show figure: set block(above: 8pt, below: 8pt)
  show figure.where(kind: table): set block(breakable: true)
  show figure.caption: set text(size: 12pt)
  set figure(gap: 6pt)
  set figure.caption(separator: [. ])
  set table(align: left + top, inset: 4pt)
  let table-note-number(n) = {
    let notes = query(footnote.entry).map(it => it.note)
    let own = notes.position(it => it.numbering == table-note-number and counter(footnote).at(it.location()).first() == n)
    let k = if own == none { n } else { notes.slice(0, own+1).filter(it => it.numbering == table-note-number).len() }
    numbering("a", k)
  }
  let body-note-number(n) = {
    let notes = query(footnote.entry).map(it => it.note)
    let own = notes.position(it => it.numbering == body-note-number and counter(footnote).at(it.location()).first() == n)
    let k = if own == none { n } else { notes.slice(0, own+1).filter(it => it.numbering == body-note-number).len() }
    str(k)
  }
  set footnote(numbering: body-note-number)
  show table: set footnote(numbering: table-note-number)
  set math.equation(numbering: "(1)")
  let field(label, content) = if has(content) { heading(numbering: none, label); content }
  let pair(label, content) = if has(content) { block(width: 100%, [*#label:* #content]) }
  let article-type = meta.at("article_type", default: "Original paper")
  let authors() = if named and au.len() > 0 {
    block(width: 100%, {
      au.map(a => {
        strong(a.name)
        let n = affs.position(x => x == a.at("affiliation", default: ""))
        if n != none { super(str(n+1)) }
        if a.at("corresponding", default: false) { super("*") }
      }).join(", ")
    })
    for (i, a) in affs.enumerate() { block(width: 100%, [#super(str(i+1)) #a]) }
    for a in au.filter(a => a.at("corresponding", default: false)) { pair("Corresponding author", a.at("email", default: "")) }
  }
  let conflict() = if has(s("competing-interests")) { s("competing-interests") }
    else if g("conflict_status") == "No competing interests" { [The authors declare no competing interests.] }
  let capture(content) = {
    show figure: f => context {
      if f.kind in (table, image) {
        let p = oni-parts(f)
        let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
        let nr = if f.numbering == none { none } else { numbering(f.numbering, n) }
        pdf.artifact([#metadata((kind: f.kind, nr: nr,
          body: if p == none { f.body } else { p.body },
          title: if p == none { if f.caption == none { none } else { f.caption.body } } else { p.title },
          note: if p == none { none } else { p.note },
          translated: if p == none { none } else { p.translated }))<vm-object>])
        block(above: 6pt, below: 6pt, [#if f.kind == table { [Table] } else { [Figure] } #nr — see end of manuscript.])
      } else { f }
    }
    show table: t => pdf.artifact([#metadata((kind: table, nr: none, body: t, title: none, note: none, translated: none))<vm-object>#block(above:6pt,below:6pt)[Unnumbered table — see end of manuscript.]])
    content
  }
  let references() = {
    let manual = slots.at("bib_manual", default: none)
    if has(manual) { manual }
    let languages = (cs:[Czech],sk:[Slovak],pl:[Polish],de:[German],fr:[French],es:[Spanish],pt:[Portuguese],it:[Italian],ru:[Russian],uk:[Ukrainian],zh:[Chinese],ja:[Japanese],ko:[Korean],hu:[Hungarian],ro:[Romanian],hr:[Croatian],bg:[Bulgarian])
    let entries = slots.at("bib_entries",default:()).map(e=>{
      let l = languages.at(e.lang,default:none)
      if l == none { e } else { e + (body:[#e.body #l.]) }
    })
    oni-bib-default(mode:"hanging",entries:entries,leading:8.7pt,entry-spacing:8.7pt)
  }
  if mode == "Title page" {
    pair("Manuscript type", article-type)
    pair("Manuscript title", meta.title)
    authors()
    if au.len() > 0 {
      strong[Authors’ data]
      let data = au.map(a => {
        let words = a.name.split(" ")
        let given = a.at("given_name", default: if words.len() > 1 { words.slice(0,-1).join(" ") } else { "" })
        let family = a.at("family_name", default: words.last())
        (given, family, a.at("email", default: ""), a.at("orcid", default: ""))
      }).flatten()
      table(columns: (1fr, 1fr, 1.5fr, 1.4fr), table.header([First name(s)], [Surname(s)], [E-mail], [ORCID]), ..data)
    }
    if named { pair("Citation", g("citation_line")) }
    pair("Abstract", s("abstract"))
    pair("Number of characters", g("character_count"))
    pair("Number of tables", g("table_count"))
    pair("Number of figures", g("figure_count"))
    pair("Conflict of interest", conflict())
    if named {
      pair("Acknowledgement", s("acknowledgements"))
      pair("Funding acknowledgement statement", s("funding"))
      pair("Author contributions", s("author-contributions"))
      s("author-note")
    }
  } else if mode == "Cover letter" {
    block(width: 100%, text(size: 14pt, weight: "bold", meta.title))
    authors()
    field("Accompanying letter", s("cover-letter"))
  } else if mode == "Supplement" {
    block(width: 100%, strong[Supplementary file – for online publication only])
    show figure.where(kind: image): set figure(numbering: "S1", supplement: [Supplementary Figure])
    show figure.where(kind: table): set figure(numbering: "S1", supplement: [Supplementary Table])
    set math.equation(numbering: "(S1)")
    s("supplementary-material")
    s("bibliography")
  } else {
    block(width: 100%, text(size: 14pt, weight: "bold", meta.title))
    authors()
    pair("Abstract", s("abstract"))
    if meta.keywords_list.len() > 0 { pair("Keywords", meta.keywords_list.join("; ")) }
    capture({
      field("Introduction", s("introduction"))
      s("body")
      field("Conclusion", s("conclusion"))
      if has(s("appendix")) {
        counter(heading).update(0)
        set heading(numbering: (..ns) => [Appendix #numbering("A.1", ..ns.pos())])
        show heading.where(level:1): set text(weight: "bold")
        s("appendix")
      }
      s("tables")
      s("figures")
    })
    field("Ethics statement", s("ethics-statement"))
    field("Conflict of interest", conflict())
    field("Data availability", s("data-availability"))
    field("Declaration of AI use", s("ai-declaration"))
    if named {
      field("Acknowledgement", s("acknowledgements"))
      field("Funding acknowledgement statement", s("funding"))
      field("Author contributions", s("author-contributions"))
      field("Author note", s("author-note"))
      if has(s("cover-letter")) { block(above:6pt)[The accompanying letter is available from Export part → Cover letter.] }
    }
    if has(s("supplementary-material")) { block(above:6pt)[Supplementary material is available from Export part → Supplement.] }
    if has(s("bibliography")) or has(slots.at("bib_manual",default:none)) {
      heading(numbering:none)[References]
      references()
    }
    context {
      let all = query(<vm-object>).map(x => x.value)
      for p in all.filter(p => p.kind == table) + all.filter(p => p.kind == image) {
        pagebreak(weak: true)
        let cap = if p.nr != none or p.title != none { [#if p.nr != none { if p.kind == table { [Table] } else { [Figure] }; [ #p.nr.] } #if p.title != none { p.title }] } else { none }
        figure(p.body, kind: p.kind, numbering: none, supplement: [], caption: cap, outlined: false)
        if p.note != none { p.note }
        if p.translated != none { p.translated }
      }
      s("figure-legends")
    }
  }
}
