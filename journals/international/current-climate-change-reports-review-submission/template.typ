#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let double = false
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let named = not meta.is_blind
  let part=meta.at("document_part", default:"main")
  let ack-front = true
  let authors = if named { meta.authors } else { () }
  let names = authors.map(a => a.name)
  let split-aff(a) = a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(v=>v!="").dedup()
  let affs = authors.map(split-aff).flatten().dedup()
  let correspond(a) = a.at("corresponding", default: false)
  let equal(a) = a.at("equal_contribution", default: false)
  let review = meta.at("review_spacing", default: false)
  let lead = if review { 12pt } else { 4pt }
  let opening = if double { 50pt } else { 60pt }
  let body-width = if double { 160mm } else { 372pt }
  let email(a) = a.at("email", default: "")
  let emails(q) = authors.filter(a => correspond(a)==q and email(a)!="").map(a=>link("mailto:"+email(a),email(a)))
  let cn = emails(true)
  let cn-other = emails(false)
  let inner = if double { 66.9pt } else { 100.1pt }
  let outer = if double { 74.8pt } else { 124.6pt }
  let ruler = context {
    let pg = counter(page).get().first()
    let odd = calc.odd(pg)
    let x = if odd { if double {552.26pt} else {487.58pt} } else { if double {50.84pt} else {100.68pt} }
    let y = if double {77.13pt} else {75.49pt}
    let n = if double {51} else {46}
    set text(font: latin-serif.slice(4), size: 10pt, top-edge: 0.8em, bottom-edge: 0pt)
    for i in range(n) {
      let tag = str((pg - 1) * n + i + 1)
      place(top + left, dx: x, dy: y + i * 12pt, "0" * calc.max(0, 3 - tag.len()) + tag)
    }
  }
  let declarations = ("funding","competing-interests","ethics","consent-publication","data-availability","materials-availability","code-availability","author-contributions")
  let lab = ([Funding], [Competing interests], [Ethics approval and consent to participate], [Consent for publication], [Data availability], [Materials availability], [Code availability], [Author contribution])
  set document(title: meta.title, author: names)
  set columns(gutter: 8mm)
  set page(paper: "a4", columns: if double {2} else {1},
    margin: (inside: inner, outside: outer, top: 26mm, bottom: if double {55mm} else {76.75mm}),
    foreground: if meta.at("line_numbers", default: false) { ruler } else { none },
    footer-descent: 20pt, footer: context {
      set par(leading: 4pt, spacing: 0pt, first-line-indent: 0pt)
      align(center, text(size: 10pt, counter(page).display()))
    })
  set text(font: latin-serif.slice(4), lang: meta.lang_code, size: 10pt, top-edge: 0.8em, bottom-edge: 0pt)
  set par(leading: lead, spacing: lead, justify: true, first-line-indent: (amount: 15pt, all: false))
  set heading(numbering: "1.1")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)): set heading(numbering:none) 
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 12pt, below: 6pt, sticky: true)
  show heading.where(level: 1): set text(size: 14pt, weight: "bold")
  show heading.where(level: 1): set block(below: if review {21pt} else {13pt})
  show heading.where(level: 2): set text(size: 12pt, weight: "bold")
  show heading.where(level: 2): set block(above: if review { if double {24pt} else {45pt} } else {16pt}, below: if review {18pt} else {6pt})
  show heading.where(level: 3): set text(size: 11pt, weight: "bold")
  show link: set text(fill: rgb("#0000a0"))
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set align(left)
  show table: it => align(center, block(breakable: true, stroke:(bottom:0.75pt), it))
  show table.header: strong
  show table: set text(size: 8pt)
  show table: set par(leading: 3.1pt, first-line-indent: 0pt)
  set table(stroke: (_, y) => (top: if y == 0 { 0.75pt }, bottom: if y == 0 { 0.5pt }), inset: (x: 4pt, y: 2.5pt))
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 8pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3.1pt, justify: false)
  show figure.caption: it => context {
    let mark = if it.numbering == none { [] } else { strong[#it.supplement #it.counter.display(it.numbering)] }
    let cap = [#if mark != [] { mark; h(0.7em) }#it.body]
    if it.kind == image { block(width:100%,align(left,cap)) } else { align(left,cap) }
  }
  show footnote.entry: set text(size: 7pt)
  show footnote.entry: set par.line(numbering: none)
  show footnote.entry: set par(leading: 2.4pt, spacing: 3pt, first-line-indent: 0pt)
  set footnote.entry(clearance: if double {18pt} else {8pt}, gap: 5.75pt,
    separator: line(length: if double {100%} else {37mm}, stroke: 0.2mm))
  let letter-table-note = true
  show footnote.entry: e => context {
    if not letter-table-note or not query(<sn-table-note>).any(m => m.value.loc == e.note.location()) { e }
  }
    let table-body(body) = context {
      let start = here()
      counter("sn-table-note").update(0)
      {
        show footnote: f => {
          counter("sn-table-note").step()
          context {
            let mark = numbering("a", counter("sn-table-note").get().first())
            [#super(mark)#metadata((loc:f.location(), mark:mark, body:f.body))<sn-table-note>]
          }
        }
        body
      }
      context for m in query(selector(<sn-table-note>).after(start).before(here())) {
        block(width:100%, above:4pt, text(size:8pt)[#super(m.value.mark) #m.value.body])
      }
    }
  show: if letter-table-note { oni-figures.with(layout: p => if p.kind == table {
      p.words
      if p.above { p.captions; v(5pt, weak:true) }
      table-body(p.body)
      if not p.above { v(5pt, weak:true); p.captions }
      if p.note != none { block(width:100%, above:4pt, p.note) }
      p.footnotes
    } else { oni-figure-layout(p) }) } else { body => body }
  show raw: set text(font: mono-stack, size: 9pt)
  show raw.where(block: true): oni-raw-block
  show quote.where(block: true): it => block(inset:(left:1em), text(size:9pt,it.body))
  show figure.where(kind: "theorem"): set text(size: 9pt, style: "italic")
  show figure.where(kind: "definition"): set text(size: 9pt)
  if part=="supplement"{
    if meta.title!=""{block(text(size:14pt,weight:"bold",meta.title))}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if "supporting-information" in slots{heading(numbering:none)[Supplementary material];slots.at("supporting-information")}
    if "supplementary-information" in slots{slots.at("supplementary-information")}
    if "bibliography" in slots{heading(numbering:none)[References];render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:10pt)}
    return
  }
  let note-keys = ("title-note","author-note").filter(k => named and k in slots)
  let front-notes() = {
    if note-keys.len()>0 {
      block(height:0pt, above:0pt, below:0pt, {
        for k in note-keys { footnote(numbering: _=>"", slots.at(k)) }
      })
    }
  }
  let front = {
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    v(opening + if review { 8pt } else { 0pt })
    let category = meta.at("article_type", default: "")
    if category != "" { block(text(size: 10pt, category)); v(8pt) }
    align(center, block(sticky: true, text(size: 17pt, weight: "regular", meta.title)))
    let subtitle = meta.at("subtitle", default: "")
    if subtitle != "" { v(9pt); align(center, block(text(size: 14pt, subtitle))) }
    if names.len() > 0 {
      v(21pt)
      let by = authors.map(a => {
        let ni = split-aff(a).map(s => str(affs.position(t => t == s) + 1)).join(",")
        let signs = ni + (if correspond(a) { "*" } else { "" }) + (if equal(a) { "†" } else { "" })
        [#a.name#if signs != "" { super(signs) }]
      }).join([, ], last: [ and ])
      align(center, block(sticky: affs.len()>0, text(size: 12pt, by)))
      v(8pt)
      for (i, addr) in affs.enumerate() {
        let sign = authors.any(a=> correspond(a) and split-aff(a).at(0, default: "")==addr)
        align(center, block(text(size: 11pt)[#super(str(i+1) + if sign {"*"} else {""})#addr]))
      }
      if cn.len() + cn-other.len()>0 or authors.any(equal) {
        v(30pt)
        align(center, block({
          set text(size: 11pt)
          if cn.len()>0 { block([#super("*")Corresponding author(s). E-mail(s): #cn.join([; ]);]) }
          if cn-other.len()>0 { block([Contributing authors: #cn-other.join([; ]);]) }
          if authors.any(equal) {
            block([#super("†")#meta.at("equal_contribution_text", default: "These authors contributed equally to this work.")])
          }
        }))
      }
      for a in authors{let o=a.at("orcid",default:"");if o not in ("",none){align(center,text(size:10pt,[#a.name: ORCID #o]))}}
      if "present-address" in slots { align(center, text(size: 10pt, slots.at("present-address"))) }
    }
    if ack-front and named and "acknowledgements" in slots {
      block(above:8pt, [#strong[Acknowledgements.] #slots.acknowledgements])
    }
    let review-abstract=(("abstract-purpose-review",[Purpose of Review]),("abstract-recent-findings",[Recent Findings]),("abstract-summary",[Summary]))
    let has-abstract="abstract" in slots or review-abstract.any(x=>x.first() in slots)
    if has-abstract or meta.keywords_list.len() > 0 {
      v(21pt)
      block(inset: (x: 24pt), {
        if has-abstract {
          set text(size: 9pt)
          align(center, block(sticky: true, strong[Abstract]))
          v(3pt)
          set par(justify: true, leading: 4.3pt, first-line-indent: 0pt)
          if "abstract" in slots{slots.abstract;parbreak()}
          for (k,label) in review-abstract{if k in slots{block(above:5pt,[#strong(label) #slots.at(k)]);parbreak()}}
        }
        if meta.keywords_list.len() > 0 {
          v(8pt)
          block(text(size: 8pt)[#strong[Keywords:] #meta.keywords_list.join(", ")])
        }
      })
    }
    v(if double {36pt} else if review {50pt} else {39pt})
  }
  if double {
    context {
      if measure(front, width: body-width).height > 175mm {
        set page(columns: 1)
        front-notes()
        front
      } else {
        place(top + left, scope: "parent", float: true, clearance: 0pt, block(width: 100%, front))
        front-notes()
      }
    }
  } else { front-notes(); front }
  counter(footnote).update(0)
  slots.body
  let section(t,c) = { heading(t, numbering: none); c }
  let small-section(t,c) = { heading(t, level: 2, numbering: none); c }
  let run(t,c) = block(above:6pt, [#strong[#t.] #c])
  if "supplementary-information" in slots { run([Supplementary information], slots.at("supplementary-information")) }
  if "supporting-information" in slots{if part=="complete"{heading(numbering:none)[Supporting information];slots.at("supporting-information")}else{[Supporting information is supplied separately.]}}
  if named and not ack-front and "acknowledgements" in slots { run([Acknowledgements], slots.acknowledgements) }
  let identity = ("funding", "author-contributions")
  let explicit-na = declarations.filter(k => meta.at(if k=="author-contributions"{"na_author_contribution"}else{"na_"+k.replace("-","_")},default:false))
  let statements-heading = true
  let declaration-source(k)=if not named and k in ("competing-interests","data-availability"){k+"-blind"}else{k}
  let relevant = declarations.filter(k => (declaration-source(k) in slots or k in explicit-na or (statements-heading and k=="competing-interests")) and (named or k not in identity))
  if relevant.len() > 0 or (named and "declarations" in slots) {
    heading(numbering: none, if statements-heading {[Statements and Declarations]}else{[Declarations]})
    if named and "declarations" in slots { slots.at("declarations") }
    for (i,k) in declarations.enumerate() {
      if k in relevant {
        let value=slots.at(declaration-source(k),default:none)
        if value not in (none,[],[ ]){small-section(lab.at(i),value)}else if k in explicit-na{small-section(lab.at(i),[Not applicable])}else if statements-heading and k=="competing-interests"{small-section(lab.at(i),[])}
      }
    }
  }
  if "ai-declaration" in slots { small-section([AI use disclosure], slots.at("ai-declaration")) }
  if "appendix" in slots {
    let d = slots.appendix
    let parts = if d.func() == [].func() { d.children } else { (d,) }
    let a = 0
    counter(heading).update(0)
    let continuous-figures = false
    if not continuous-figures {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
    }
    counter(math.equation).update(0)
    set heading(numbering: (..args) => {
      let n=args.pos()
      if n.len()==1 { [Appendix #numbering("A",n.first())] } else { numbering("A.1",..n) }
    })
    for p in parts {
      if p.func() == heading and p.depth == 1 {
        a += 1
        p
      } else {
        let n=calc.max(a,1)
        set figure(numbering: i=>numbering("A1",n,i)) if not continuous-figures
        set math.equation(numbering: i=>[(#numbering("A1",n,i))])
        p
      }
    }
  }
  if slots.bibliography != none and slots.bibliography != [] {
    section([References], render-bib(slots.bibliography, size:10pt, leading:lead, entry-spacing:10pt))
  } else if slots.at("bib_manual",default:none) not in (none,[],[ ]) { section([References],slots.at("bib_manual")) }
  if named and "biography" in slots { text(size: 8pt, slots.at("biography")) }
}
