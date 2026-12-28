#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let mode = meta.at("export_part", default: "Manuscript")
  let named = not meta.is_blind
  let au = if named { meta.authors } else { () }
  let affs = au.map(a => a.at("affiliation", default: "")).filter(has).dedup()
  set document(title: meta.title, author: au.map(a => a.name))
  set page(paper: "a4", margin: 30mm, numbering: "1", number-align: bottom + right)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
  set par.line(numbering: "1", numbering-scope: "document") if mode in ("Manuscript", "Complete") and meta.at("line_numbers", default: true)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 16pt, below: 15.6pt, sticky: true)
  show heading.where(level:1): h => upper(h)
  show heading.where(level:2):set text(style: "italic", weight:"regular")
  show heading.where(level:3):set text(style: "italic", weight:"regular")
  show heading.where(level:4):set text(style: "italic", weight: "regular")
  set math.equation(numbering: "(1)")
  show figure: set block(above: 8pt, below: 8pt)
  show figure.where(kind: table): set block(breakable: true)
  set figure(gap: 6pt)
  set table(align: left + top, stroke: 0.5pt + black)
  set footnote.entry(separator: []) if mode == "Tables and figures"
  show footnote.entry: e => context {
    if mode != "Tables and figures" or not query(<va-source-note>).any(m=>m.value==e.note.location()) {e}
  }
  let field(label, content) = if has(content) { heading(numbering: none, label); content }
  let pair(label, content) = if has(content) { block(width:100%, [*#label:* #content]) }
  let conflict() = if has(s("competing-interests")) { s("competing-interests") }
    else if meta.at("conflict_status", default:"Unspecified") == "No competing interests" { [The authors declare no competing interests.] }
  let authors() = if named and au.len() > 0 {
    block(width:100%, {
      au.map(a => {
        a.name
        let n = affs.position(x => x == a.at("affiliation",default:""))
        if n != none { super(str(n+1)) }
        if a.at("corresponding",default:false) { super("*") }
      }).join(", ")
    })
    for (i,a) in affs.enumerate() { block(width:100%, [#super(str(i+1)) #a]) }
    if au.any(a => a.at("corresponding",default:false)) { v(1fr) }
    for a in au.filter(a => a.at("corresponding",default:false)) {
      pair("Corresponding author", a.name)
      pair("E-mail", a.at("email",default:""))
      pair("Phone/fax",meta.at("correspondence_phone",default:""))
      pair("Mailing address", meta.at("correspondence_address",default:""))
    }
    s("author-note")
  }
  let capture(content, prompt: true) = {
    show figure: f => context {
      if f.kind in (table,image) {
        let p = oni-parts(f)
        let n = counter(figure.where(kind:f.kind)).at(f.location()).first()
        let nr = if f.numbering == none { none } else { numbering(f.numbering,n) }
        pdf.artifact([#metadata((kind:f.kind,nr:nr,
          body:if p==none {f.body}else{p.body},
          title:if p==none {if f.caption==none {none}else{f.caption.body}}else{p.title},
          translated:if p==none{none}else{p.translated},
          note:if p==none{none}else{p.note}))<va-object>])
        if prompt {
          block(above:6pt,below:6pt, [#if f.kind == table { [Insert Table] } else { [Insert Figure] } #nr here — #if mode == "Complete" { [see end of manuscript.] } else { [select Export part → Tables and figures.] }])
        }
      } else if prompt { f }
    }
    show table: t => pdf.artifact([
      #metadata((kind:table,nr:none,body:t,title:none,translated:none,note:none))<va-object>
      #if prompt {
        block(above:6pt,below:6pt,[Unnumbered table — #if mode == "Complete" { [see end of manuscript.] } else { [select Export part → Tables and figures.] }])
      }
    ])
    if prompt { content } else {
      show selector(text).or(raw).or(quote): none
      show heading: none
      show ref: none
      show math.equation: none
      show footnote: f => context { pdf.artifact([#metadata(f.location())<va-source-note>]) }
      show list: none
      show enum: none
      show parbreak: none
      pdf.artifact(content)
    }
  }
  let plain(c) = {
    if c == none { "" }
    else if c.has("text") { c.text }
    else if c.has("children") { c.children.map(plain).join("") }
    else if c.has("body") { plain(c.body) }
    else { "" }
  }
  let method-title(h) = lower(plain(h.body)) in ("methods", "material and methods", "materials and methods", "methodology")
  let contains-method(c) = {
    if c == none { false }
    else if c.func() == heading { method-title(c) }
    else if c.has("children") { c.children.any(contains-method) }
    else if c.has("body") { contains-method(c.body) }
    else { false }
  }
  let method-details() = {
    pair("Ethical approval", s("ethics-statement"))
    pair("Consent", s("consent"))
    s("methods")
  }
  let flow() = {
    field("Introduction",s("introduction"))
    let details = has(s("methods")) or has(s("ethics-statement")) or has(s("consent"))
    if contains-method(s("body")) and details {
      show heading: h => context {
        h
        let own = query(heading).filter(method-title)
        if method-title(h) and own.len()>0 and own.first().location()==h.location() { method-details() }
      }
      s("body")
    } else {
      if details {
        heading(numbering:none)[Material and Methods]
        method-details()
      }
      s("body")
    }
    field("Conclusions",s("conclusion"))
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>[Appendix #numbering("A.1",..ns.pos())])
      s("appendix")
    }
    s("tables")
    s("figures")
  }
  if mode=="Cover letter" {
    block(width:100%, strong[Acta Veterinaria Belgrade — Cover letter])
    block(width:100%,strong(meta.title))
    if named {
      for a in au {
        block(width:100%, strong(a.name))
        a.at("affiliation",default:"")
        parbreak()
        a.at("email",default:"")
        parbreak()
        v(16pt)
        line(length:55mm)
        [Signature]
        parbreak()
      }
      field("Authorship contribution",s("author-contributions"))
    }
    field("Declaration of competing interest",conflict())
    s("cover-letter")
  } else {
    if mode != "Tables and figures" {
      block(width:100%,strong(meta.at("article_type",default:"Original research")))
      block(width:100%,text(size:12pt,weight:"bold",upper(meta.title)))
      authors()
      if has(s("abstract")) or has(s("body")) or has(s("introduction")) or has(s("methods")) or has(s("bibliography")) {pagebreak(weak:true)}
      field("SUMMARY",s("abstract"))
      if meta.keywords_list.len()>0 { pair("Key words",meta.keywords_list.sorted().join("; ")) }
      capture(flow())
      if named {
        field("Financial support/statement",s("funding"))
        field("Authorship contribution",s("author-contributions"))
      }
      field("Declaration of competing interest",conflict())
      if named {
        field("Acknowledgments",s("acknowledgements"))
        if has(s("cover-letter")) { block(above:6pt)[The cover letter is available from Export part → Cover letter.] }
      }
      if has(s("bibliography")) or has(slots.at("bib_manual",default:none)) {
        pagebreak(weak:true)
        heading(numbering:none)[References]
        render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
      }
      if has(s("abstract-sr")) {
        heading(numbering:none)[SAŽETAK]
        text(lang:"sr",s("abstract-sr"))
      }
      if has(meta.at("keywords_sr",default:"")) {pair("Ključne reči",meta.at("keywords_sr",default:""))}
    } else {
      // Preserve metadata from the full manuscript without printing its text.
      block(width:100%,strong(meta.title))
      block(width:100%,strong[Tables and figures])
      capture(flow(),prompt:false)
    }
    context {
      let all = query(<va-object>).map(x=>x.value)
      if mode == "Manuscript" {
        if all.len()>0 or has(s("figure-legends")) {
          pagebreak(weak:true)
          heading(numbering:none)[Figure legends and table headings]
          for p in all {
            if p.nr!=none or p.title!=none {
              [#if p.nr!=none { if p.kind==table { [Table] } else { [Figure] }; [ #p.nr.] } #if p.title!=none { p.title }]
              parbreak()
            }
            if p.note!=none { p.note }
            if p.translated!=none {p.translated}
          }
          s("figure-legends")
        }
      } else {
        for (i,p) in all.enumerate() {
          if i > 0 or mode == "Complete" { pagebreak(weak:true) }
          let cap=if p.nr!=none or p.title!=none { [#if p.nr!=none {if p.kind==table {[Table]}else{[Figure]};[ #p.nr.]} #if p.title!=none {p.title}] }else{none}
          figure(p.body,kind:p.kind,numbering:none,supplement:[],caption:cap,outlined:false)
          if p.note!=none{p.note}
          if p.translated!=none{p.translated}
        }
        s("figure-legends")
      }
    }
  }
}
