#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let named = not meta.is_blind
  let mode=meta.at("document_part",default:"main")
  let slots=if meta.is_blind{let r=slots;for (k,safe) in (("code-availability","code-availability-blind"),("data-availability","data-availability-blind"),("ai-declaration","ai-declaration-blind")){if k in r{let _=r.remove(k)};if safe in r{r.insert(k,r.at(safe))}};r}else{slots}
  let authors = if named { meta.authors } else { () }
  let names = authors.map(a => a.name)
  let split-aff(a) = a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(v=>v!="").dedup()
  let affs = authors.map(split-aff).flatten().dedup()
  let correspond(a) = a.at("corresponding", default: false)
  let equal(a) = a.at("equal_contribution", default: false)
  let review = meta.at("review_spacing", default: false)
  let lead = if review { 12pt } else { 4pt }
  let opening = 60pt
  let email(a) = a.at("email", default: "")
  let emails(q) = authors.filter(a => correspond(a)==q and email(a)!="").map(a=>link("mailto:"+email(a),email(a)))
  let cn = emails(true)
  let cn-other = emails(false)
  let inner = 100.1pt
  let outer = 124.6pt
  let ruler = context {
    let pg = counter(page).get().first()
    let odd = calc.odd(pg)
    let x = if odd {487.58pt}else{100.68pt}
    let y = 75.49pt
    let n = 46
    set text(font: latin-serif.slice(4), size: 10pt, top-edge: 0.8em, bottom-edge: 0pt)
    for i in range(n) {
      let tag = str((pg - 1) * n + i + 1)
      place(top + left, dx: x, dy: y + i * 12pt, "0" * calc.max(0, 3 - tag.len()) + tag)
    }
  }
  let declarations = ("funding","competing-interests","ethics","consent-publication","data-availability","materials-availability","code-availability","author-contribution")
  let lab = ([Funding], [Competing interests], [Ethics approval and consent to participate], [Consent for publication], [Data availability], [Materials availability], [Code availability], [Author contribution])
  set document(title:meta.title,author:names,keywords:meta.keywords_list)
  set page(paper:"a4",columns:1,
    margin: (inside: inner, outside: outer, top: 26mm, bottom:76.75mm),
    foreground: if meta.at("line_numbers", default: false) { ruler } else { none },
    footer-descent: 20pt, footer: context {
      set par(leading: 4pt, spacing: 0pt, first-line-indent: 0pt)
      align(center, text(size: 10pt, counter(page).display()))
    })
  set text(font: latin-serif.slice(4), lang: meta.lang_code, size: 10pt, top-edge: 0.8em, bottom-edge: 0pt)
  set par(leading: lead, spacing: lead, justify: true, first-line-indent: (amount: 15pt, all: false))
  set heading(numbering: "1.1")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 12pt, below: 6pt, sticky: true)
  show heading.where(level: 1): set text(size: 14pt, weight: "bold")
  show heading.where(level: 1): set block(below: if review {21pt} else {13pt})
  show heading.where(level: 2): set text(size: 12pt, weight: "bold")
  show heading.where(level: 2): set block(above: if review{45pt}else{16pt}, below: if review {18pt} else {6pt})
  show heading.where(level: 3): set text(size: 11pt, weight: "bold")
  show link: set text(fill: rgb("#0000a0"))
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set align(left)
  show table.header: strong
  show table: set text(size: 8pt)
  show table.cell: set par(leading:3.1pt,first-line-indent:0pt)
  set table(stroke:(x:none,y:.5pt),inset:(x:4pt,y:2.5pt))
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
  set footnote.entry(clearance:8pt,gap:5.75pt,separator:line(length:37mm,stroke:.2mm))
  show raw: set text(font: mono-stack, size: 9pt)
  show raw.where(block: true): oni-raw-block
  show quote.where(block:true):set text(size:9pt)
  show figure.where(kind: "theorem"): set text(size: 9pt, style: "italic")
  show figure.where(kind: "definition"): set text(size: 9pt)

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
      for a in authors{let orcid=a.at("orcid",default:"");if orcid not in ("",none){align(center,text(size:10pt,[#a.name: ORCID #orcid]))}}
      if "present-address" in slots { align(center, text(size: 10pt, slots.at("present-address"))) }
      for a in authors{for (v,k) in ((a.at("present_address",default:""),"Present address"),(a.at("note",default:""),"Author note")){if v not in ("",none){align(center,text(size:10pt,[#a.name — #k: #v]))}}}
    }
    if "abstract" in slots or meta.keywords_list.len() > 0 or meta.at("msc_codes",default:"")!="" {
      v(21pt)
      block(inset: (x: 24pt), {
        if "abstract" in slots {
          set text(size: 9pt)
          align(center, block(sticky: true, strong[Abstract]))
          v(3pt)
          set par(justify: true, leading: 4.3pt, first-line-indent: 0pt)
          slots.abstract
        }
        if meta.keywords_list.len() > 0 {
          v(8pt)
          block(text(size: 8pt)[#strong[Keywords:] #meta.keywords_list.join(", ")])
        }
        for k in ("MSC",) {
          let custom = meta.at("msc_codes",default:"")
          let code = if custom!="" {custom} else {meta.at("classification_codes",default:(:)).at(k,default:"")}
          if code != "" { block(text(size: 8pt)[#strong[#k:] #code]) }
        }
      })
    }
    v(if review {50pt}else{39pt})
  }
  if mode=="supplement"{
    set page(margin:1in,foreground:none)
    heading(numbering:none)[Supplementary Material]
    if meta.title!=""{strong(meta.title);parbreak()}
    if "supplementary" in slots{slots.supplementary}
    if slots.at("bibliography",default:none)!=none{heading(numbering:none)[References];render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:10pt)}else if slots.at("bib_manual",default:none) not in (none,[],[ ]){heading(numbering:none)[References];slots.bib_manual}
    return
  }
  front-notes();front
  counter(footnote).update(0)
  slots.body
  let section(t,c) = { heading(t, numbering: none); c }
  let small-section(t,c) = { heading(t, level: 2, numbering: none); c }
  let run(t,c) = block(above:6pt, [#strong[#t.] #c])
  if "supplementary-information" in slots { run([Supplementary information], slots.at("supplementary-information")) }
  if named and "acknowledgements" in slots { run([Acknowledgements], slots.acknowledgements) }
  let identity = ("funding", "author-contribution")
  let explicit-na = declarations.filter(k=>k!="code-availability" and meta.at("na_"+k.replace("-","_"),default:false))
  let relevant = declarations.filter(k => (k in slots or k in explicit-na or k in ("competing-interests","code-availability","data-availability")) and (named or k not in identity))
  if relevant.len() > 0 {
    heading(numbering: none, [Statements and Declarations])
    for (i,k) in declarations.enumerate() {
      if k in relevant {
        let value=slots.at(k,default:none)
        if value not in (none,[],[ ]){small-section(lab.at(i),value)}else if k in explicit-na{small-section(lab.at(i),[Not applicable])}else if k in ("competing-interests","code-availability","data-availability"){small-section(lab.at(i),[])}
      }
    }
  }
  if "ai-declaration" in slots { small-section([AI use disclosure], slots.at("ai-declaration")) }
  if "appendix" in slots {
    let d = slots.appendix
    let parts = if d.func() == [].func() { d.children } else { (d,) }
    let a = 0
    counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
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
        set figure(numbering: i=>numbering("A1",n,i))
        set math.equation(numbering: i=>[(#numbering("A1",n,i))])
        p
      }
    }
  }
  if slots.at("bibliography",default:none) not in (none,[],[ ]){section([References],render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:10pt))}else if slots.at("bib_manual",default:none) not in (none,[],[ ]){section([References],slots.bib_manual)}
  if "supplementary" in slots{if mode=="complete"{pagebreak(weak:true);section([Supplementary Material],slots.supplementary)}else{block(emph[Supporting material is supplied separately.])}}
}
