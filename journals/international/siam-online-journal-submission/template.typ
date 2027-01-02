#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let siam-blue=rgb("#005288")
  let siam-rule=rgb("#999b9c")
  let part=meta.at("document_part",default:"main")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let affiliation(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let email(a) = a.at("email", default: "")
  let units=authors.map(affiliation).flatten().dedup()
  let symbol(n) = ("*", "†", "‡", "§", "¶", "‖", "#", "††", "‡‡").at(n - 1, default: str(n))
  let names = authors.map(a => a.name).join(", ", last: ", and ")
  let optional(k, fallback) = {
    let value = meta.at(k, default: "")
    if value == "" { fallback } else { value }
  }
  let running-title = optional("running_title", meta.title)
  let running-authors = if named { optional("running_authors", names) } else { "" }
  let submitted = meta.at("submission_date", default: "")
  let funding = named and "funding" in slots
  set document(title: meta.title, author: authors.map(a => a.name))
  set text(font: latin-serif, size: 10.91pt, lang: "en", top-edge: 10.91pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 18pt, all: true), leading: 2.64pt, spacing: 2.64pt, justify: true)
  set page(
    width: 612pt, height: 841.89pt,
    margin: (left: 72pt, right: 97.13pt, top: 95.4pt, bottom: 151.8pt),
    header-ascent: 11pt, footer-descent: 10pt,
    header: context {
      let n = here().page()
      if n > 1 {
        set text(font: latin-sans, size: 9pt, fill: siam-blue)
        set par(first-line-indent: 0pt, justify: false)
        let odd = calc.odd(n)
        let running = upper(if odd { running-title } else { running-authors })
        if odd {
          grid(columns: (1fr, 18pt), align(left,running),align(right,str(n)))
        } else {
          grid(columns: (18pt, 1fr), align(left, str(n)), align(right, running))
        }
        pdf.artifact(line(length:100%,stroke:2pt+siam-rule))
      }
    },
    footer: context {
      set par(first-line-indent: 0pt, justify: false)
      align(center, {
        if here().page() == 1 { block(below: 4pt, text(font:latin-sans,fill:siam-blue,size:9pt,str(1))) }
        if meta.at("line_numbers",default:true) { text(size:8pt,style:"italic",fill:gray,"This manuscript is for review purposes only.") }
      })
    },
  )
  set par.line(numbering: n => text(size: 8pt, fill: gray, str(n)), number-clearance: 9pt, numbering-scope: "document") if meta.at("line_numbers",default:true) and part not in ("supplement","cover-letter")
  show footnote.entry: set par.line(numbering: none)
  show table: set par.line(numbering: none)
  show table: set text(size: 9pt)
  show footnote.entry: set text(font:latin-sans,size:9pt)
  set footnote.entry(separator: line(length: 100%, stroke: .6pt+siam-rule), clearance: 7pt, gap: 2pt)
  set heading(numbering: "1.1.")
  show heading: it => {
    let marker = if it.numbering == none { [] } else { context numbering(it.numbering,..counter(heading).at(it.location())) + h(.5em) }
    let caption = if it.body == [] { marker } else { marker + it.body + [.] }
    if it.level <= 3 { text(font:latin-sans,size:10.91pt,fill:siam-blue,weight:"bold",caption) } else { text(font:latin-sans,size:10.91pt,fill:siam-blue,style:"italic",caption) }
    h(.5em)
  }
  let environments = ("theorem", "lemma", "corollary", "proposition", "definition", "algorithm")
  let reset-section = () => {
    counter(math.equation).update(0)
    for kind in environments { counter(figure.where(kind: kind)).update(0) }
  }
  let section-content(run, ch, appendix) = {
    let num(n) = if ch == 0 { str(n) } else { numbering(if appendix { "A.1" } else { "1.1" }, ch, n) }
    set math.equation(numbering: n => [(#num(n))], number-align: right)
    let special = selector(figure.where(kind:"theorem")).or(figure.where(kind:"lemma"),figure.where(kind:"corollary"),figure.where(kind:"proposition"),figure.where(kind:"definition"),figure.where(kind:"algorithm"))
    show special: set figure(numbering: num)
    let spaced = run.map(item => if item.func()==heading {v(5pt)+item} else {item}).join()
    oni-run-in-headings(spaced,levels:range(1,11))
  }
  let elements(content) = content.fields().at("children", default: (content,))
  let top-heading(it) = it.func() == heading and it.at("depth", default: 1) == 1
  let run-in(content, appendix: false) = context {
    let ch = counter(heading).get().first()
    let run = ()
    for item in elements(content) {
      let kind = item.func()
      if top-heading(item) {
        if run.len() > 0 { section-content(run, ch, appendix) }
        run = ()
        ch += 1
        reset-section()
      }
      run.push(item)
    }
    if run.len() > 0 { section-content(run, ch, appendix) }
  }
  show figure.where(kind: image): set figure(supplement: [Figure], gap: 8pt)
  show figure.where(kind: image): set block(above: 12pt, below: 12pt)
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 9pt, style: "italic")
  show: oni-figures.with(layout: p => {
    let caption = if p.number != none and p.title != none {
      align(center, text(size:9pt)[#text(font:latin-sans,weight:"bold",fill:siam-blue)[#p.number.] #emph(p.title)])
    } else { p.captions }
    p.words
    if p.above { block(sticky:true,caption); v(5pt) }
    p.body
    if not p.above { v(5pt); caption }
    if p.translated != none { block(p.translated) }
    if p.note != none { block(above:3pt,text(size:9pt,p.note)) }
    p.footnotes
  })
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt)
  show figure.caption: set align(center)
  set table(inset: (x: 4pt, y: 3pt))
  let supplement=slots.at("supplementary-information",default:none)
  let has-supplement=supplement not in (none,[],[ ],"")
  let supplemental()={
    block(width:100%,below:8pt,align(center,strong([SUPPLEMENTARY MATERIAL])))
    if meta.title!=""{block(width:100%,below:8pt,align(center,meta.title))}
    if named and authors.len()>0 {block(width:100%,below:8pt,align(center,names))}
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has-supplement{supplement}
  }
  let cover=slots.at(if named{"cover-letter"}else{"cover-letter-blind"},default:none)
  let has-cover=cover not in (none,[],[ ],"")
  let prior=slots.at(if named{"prior-publication-note"}else{"prior-publication-note-blind"},default:none)
  let has-prior=prior not in (none,[],[ ],"")
  let significance=slots.at(if named{"significance-statement"}else{"significance-statement-blind"},default:none)
  let has-significance=significance not in (none,[],[ ],"")
  let render-references()={
    if slots.bibliography not in (none,[],[ ]) {
      block(width:100%,above:11pt,below:8pt,align(center,text(font:latin-sans,fill:siam-blue,size:9pt,[REFERENCES])))
      render-bib(slots.bibliography,size:9pt,leading:2pt,entry-spacing:2pt)
    }else if slots.at("bib_manual",default:none) not in (none,[],[ ]) {
      block(width:100%,above:11pt,below:8pt,align(center,text(font:latin-sans,fill:siam-blue,size:9pt,[REFERENCES])))
      slots.at("bib_manual")
    }
  }
  if part in ("significance","cover-letter"){
    set page(paper:"us-letter",margin:1in,header:none,footer:none)
    set text(size:12pt)
    set par(justify:false,first-line-indent:0pt,leading:6pt,spacing:6pt)
    block(width:100%,below:8pt,strong(if part=="cover-letter"{[Cover letter]}else{[Significance statement]}))
    if part=="cover-letter"{
      block(width:100%,below:8pt,strong(meta.title))
      if named and authors.len()>0{names;parbreak()}
      if has-cover{cover}
    }else if has-significance{significance}
    return
  }
  if part=="supplement"{
    set page(numbering:"S1",header:none,footer:none)
    supplemental()
    render-references()
    return
  }
  let underline-title(name, value) = block(above: 7pt, below: 4pt, {
    set text(size: 9pt,top-edge:9pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    grid(columns:(if name==[Abstract.]{42.2pt}else{auto},1fr),column-gutter:3pt,text(font:latin-sans,fill:siam-blue,weight:"bold",name),value)
  })
  align(center, {
    set par(first-line-indent: 0pt, justify: false)
    set footnote(numbering: symbol)
    v(10pt)
    block(sticky: true, below: 6pt, {
      text(font:latin-sans,size:11.96pt,weight:"bold",fill:siam-blue,meta.title)
      if submitted != "" or funding or has-prior { footnote({
        if submitted != "" [Submitted to the editors #submitted.]
        if funding {
          if submitted != "" { parbreak() }
          text(font:latin-sans,fill:siam-blue,weight:"bold")[Funding:] + [ ] + slots.funding
        }
        if has-prior{
          if submitted!="" or funding{parbreak()}
          prior
        }
      }, numbering: symbol) }
    })
    if authors.len() > 0 {
      block(sticky: true, below: 10pt, text(font:latin-sans,size:10.91pt,fill:siam-blue,{
        let entries = ()
        for (i, a) in authors.enumerate() {
          let member=affiliation(a)
          let name=a.name
          let author=if member.len()==0 {
            if email(a)!="" {name+footnote(link("mailto:"+email(a),email(a)),numbering:symbol)} else {name}
          }else{
            let notes=member.map(unit=>{
              let lab=label("siam-unit-"+str(units.position(x=>x==unit)))
              if authors.slice(0,i).any(b=>unit in affiliation(b)){footnote(lab)}else{
                let emails=authors.filter(b=>unit in affiliation(b) and email(b)!="").map(email).dedup()
                let contact=emails.map(x=>link("mailto:"+x,x)).join(", ")
                let note=footnote(unit+(if emails.len()>0{[ (#contact).]}else{[.]}),numbering:symbol)
                [#note#lab]
              }
            }).join()
            name+notes
          }
          entries.push(author)
        }
        entries.join(", ", last: if authors.len() == 2 { " and " } else { ", and " })
      }))
    }
  })
  pdf.artifact(line(length:100%,stroke:4pt+siam-rule))
  v(7pt)
  counter(footnote).update(0)
  if named and "author-notes" in slots { slots.at("author-notes") }
  if "abstract" in slots { underline-title([Abstract.], slots.abstract) }
  if meta.keywords_list.len() > 0 { underline-title([Key words.], meta.keywords_list.join(", ")) }
  if meta.at("msc_codes", default: "") != "" { underline-title([MSC codes.], meta.msc_codes) }
  v(7pt)
  run-in(slots.body)
  if "conclusion" in slots {
    let c = slots.conclusion
    run-in(if elements(c).any(top-heading) { c } else { heading(depth: 1)[Conclusions] + c })
  }
  if "appendix" in slots {
    counter(heading).update(0)
    set heading(numbering: (..n) => if n.pos().len() == 1 [Appendix #numbering("A.", ..n.pos())] else { numbering("A.1.", ..n.pos()) })
    let appendix = slots.appendix
    if not elements(appendix).any(top-heading) { appendix = heading(depth: 1)[] + appendix }
    run-in(appendix, appendix: true)
  }
  if named and "acknowledgements" in slots {
    v(5pt)
    heading(numbering: none)[Acknowledgments]
    slots.acknowledgements
  }
  let ai=slots.at(if named{"ai-declaration"}else{"ai-declaration-blind"},default:none)
  if ai not in (none,[],[ ]) {
    heading(numbering:none)[AI disclosure]
    ai
  }
  render-references()
  if has-supplement and part=="main"{
    block(width:100%,above:6pt,below:6pt,text(style:"italic",[Supplementary material is supplied separately.]))
  }
  if has-supplement and part=="preview"{
    pagebreak(weak:true)
    supplemental()
  }
  for (present,heading-text,value,notice) in (
    (has-significance,[Significance statement],significance,[The significance statement is entered separately in the submission system.]),
    (has-cover,[Cover letter],cover,[The cover letter is supplied separately.]),
  ){
    if present{
      if part=="preview"{pagebreak(weak:true);heading(numbering:none,heading-text);value}
      else{block(width:100%,above:6pt,below:6pt,text(style:"italic",notice))}
    }
  }
}
