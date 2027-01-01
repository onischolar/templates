#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let double = true
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let part=meta.at("document_part",default:"main")
  let has(x)=x not in (none,[],[ ],"")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let names = authors.map(a => a.name)
  let split-aff(a) = a.at("affiliation_list",default:()).map(u=>{let n=u.at("name",default:"");
let x=authors.map(a=>a.at("affiliation_list",default:())).flatten().find(v=>v.at("name",default:"")==n and v.at("name_en",default:"") not in ("",none));
if x!=none{x.name_en}else{n}}).filter(s=>s not in ("",none)).dedup()
  let affs = authors.map(split-aff).flatten().dedup()
  let fallback=if authors.any(a=>a.at("corresponding",default:false)){none}else{authors.find(a=>a.at("email",default:"")!="")}
  let correspond(a) = a.at("corresponding", default: false) or a==fallback
  let equal(a) = a.at("equal_contribution", default: false)
  let review = false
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
  let declarations = ("funding","competing-interests","ethics","consent-publication","data-availability","materials-availability","code-availability","author-contribution")
  let lab = ([Funding], [Competing interests], [Ethics approval and consent to participate], [Consent for publication], [Data availability], [Materials availability], [Code availability], [Author contribution])
  set document(title: if has(meta.title){meta.title}else{"Manuscript"}, author: names)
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
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 12pt, below: 6pt, sticky: true)
  show heading.where(level: 1): set text(size: 14pt, weight: "bold")
  show heading.where(level: 1): set block(below: if review {21pt} else {13pt})
  show heading.where(level: 2): set text(size: 12pt, weight: "bold")
  show heading.where(level: 2): set block(above: if review { if double {24pt} else {45pt} } else {16pt}, below: if review {18pt} else {6pt})
  show heading.where(level: 3): set text(size: 11pt, weight: "bold")
  show heading.where(level:4):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show heading.where(level:5):it=>[#emph[#it.body.]#h(.3em)]
  show link: set text(fill: rgb("#0000a0"))
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set align(left)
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
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  show footnote.entry: set text(size: 7pt)
  show footnote.entry: set par.line(numbering: none)
  show footnote.entry: set par(leading: 2.4pt, spacing: 3pt, first-line-indent: 0pt)
  set footnote.entry(clearance: if double {18pt} else {8pt}, gap: 5.75pt,
    separator: line(length: if double {100%} else {37mm}, stroke: 0.2mm))
  show raw: set text(font: mono-stack, size: 9pt)
  show raw.where(block: true): oni-raw-block
  show quote.where(block: true): it => block(inset:(left:1em), text(size:9pt,it.body))
  show figure.where(kind: "theorem"): set text(size: 9pt, style: "italic")
  show figure.where(kind: "definition"): set text(size: 9pt)
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=numbering("a",n)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{
      p.body
      if p.title!=none{block(width:100%,above:4pt,[#strong(p.number) #p.title])}
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(above:3pt,p.note)}
      p.footnotes
    }
  })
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
      if "present-address" in slots { align(center, text(size: 10pt, slots.at("present-address"))) }
      for a in authors{if has(a.at("orcid",default:"")){align(center,text(size:9pt,[#a.name: #a.orcid]))}}
    }
    if "abstract" in slots or meta.keywords_list.len() > 0 {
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
        if meta.at("trial_registration",default:"")!=""{block([Trial registration: #meta.trial_registration])}
      })
    }
    if named and has(slots.at("acknowledgements",default:none)){block([*Acknowledgments:* #slots.acknowledgements])}
    v(if double {36pt} else if review {50pt} else {39pt})
  }
  if part=="title-page"{set page(columns:1);front-notes();front;return}
  if part=="supplement"{set page(columns:1);if has(meta.title){align(center,text(size:14pt,meta.title))};slots.at("supplementary",default:[]);slots.at("supplementary-caption",default:[]);if has(slots.at("bibliography",default:none)){render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:10pt)};return}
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
  let s(k)=slots.at(if meta.is_blind and k in (..declarations,"ai-methods","declarations"){k+"-blind"}else{k},default:[])
  let body=slots.at("body",default:[])
  let nodes=body.at("children",default:(body,))
  let method=nodes.position(p=>p.func()==heading and p.depth==1 and lower(number-text(p.body)) in ("methods","materials and methods","methodology"))
  let after=if method==none{nodes.len()}else{let n=nodes.slice(method+1).position(p=>p.func()==heading and p.depth==1);if n==none{nodes.len()}else{method+1+n}}
  let ai()=if has(s("ai-methods")){heading(numbering:none,level:if method==none{1}else{2},[Use of artificial intelligence]);s("ai-methods")}
  for (i,n) in nodes.enumerate(){if i==after{ai()};n}
  if after==nodes.len(){ai()}
  let section(t,c) = { heading(t, numbering: none); c }
  let small-section(t,c) = { heading(t, level: 2, numbering: none); c }
  if has(slots.at("supplementary-information",default:none)){section([Supplementary information],slots.supplementary-information)}
  let explicit-na=declarations.filter(k=>meta.at("na_"+k.replace("-","_"),default:false))
  if has(body) or declarations.any(k=>has(s(k))) or has(s("declarations")){
    heading(numbering:none)[Statements and Declarations]
    if has(s("declarations")){s("declarations")}
    for (i,k) in declarations.enumerate(){
      if has(s(k)){small-section(lab.at(i),s(k))}
      else if k in explicit-na{small-section(lab.at(i),[Not applicable])}
      else if has(body) and k in ("competing-interests","data-availability"){heading(level:2,numbering:none,lab.at(i))}
    }
  }
  if "appendix" in slots {
    let d = slots.appendix
    let parts = if d.func() == [].func() { d.children } else { (d,) }
    let a = 0
    counter(heading).update(0)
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
        p
      }
    }
  }
  if has(slots.at("bibliography",default:none)) or has(slots.at("bib_manual",default:none)){
    heading(numbering:none,[References]);if has(slots.at("bibliography",default:none)){render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:10pt)}else{slots.at("bib_manual")}
  }
  if part=="preview"{if has(slots.at("supplementary",default:none)){section([Supplementary material],slots.supplementary)};if has(slots.at("supplementary-caption",default:none)){slots.supplementary-caption}}else if has(slots.at("supplementary",default:none)) or has(slots.at("supplementary-caption",default:none)){block([Supplementary material is supplied separately.])}
}
