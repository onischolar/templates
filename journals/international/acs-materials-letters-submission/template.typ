#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let material = true
  let jpc = meta.at("journal_name",default:"materials")=="jpc"
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability", "competing-interests") { k+"-blind" } else { k }, default:[])
  let has(x) = x not in (none,"",[],(),[ ])
  let title = meta.at("title",default:"")
  let part = meta.at("document_part",default:"preview")
  let authors = if meta.is_blind {()} else {meta.authors}
  let units(a) = a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let addresses = authors.map(units).flatten().dedup(key:u=>u.name)
  let marks(a) = units(a).map(u=>str(addresses.position(v=>v.name==u.name)+1)).join(",")
  let contacts = authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
  let doubled = meta.at("review_spacing",default:"double")=="double"
  let lead = if doubled {18pt} else {5pt}
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1")
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:.8em,bottom-edge:0pt)
  set par(first-line-indent:(amount:18pt,all:false),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,justify:false,leading:5pt)
  show heading: set block(above:14pt,below:7pt,sticky:true)
  show heading.where(level:2): set text(size:11pt)
  show heading.where(level:3): set text(size:11pt,style:"italic")
  show heading.where(level:4): set text(size:10pt,style:"italic")
  show heading.where(level:5): set text(size:10pt,weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(size:10pt)
  show figure.caption: set par(first-line-indent:0pt,justify:false,leading:4pt)
  show figure.caption.where(position:top): set block(sticky:true)
  set table(inset:(x:4pt,y:4pt))
  show table: set text(font:latin-serif,size:10pt)
  show table.cell: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry: set text(size:9pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4pt)
  set math.equation(numbering:"(1)")
  let section(k,label) = {
    if has(s(k)) {heading(level:1,numbering:none,outlined:false,label);s(k)}
  }
  let references() = {
    let manual = s("bib_manual")
    let automatic = s("bibliography")
    if has(manual) or has(automatic) {
      pagebreak(weak:true)
      heading(level:1,numbering:none,outlined:false)[References]
      if has(automatic) {render-bib(automatic,size:11pt,leading:16.5pt,entry-spacing:16.5pt,hanging-indent:12pt)}
      else {manual}
    }
  }
  let front() = {
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
    if has(title) {block(width:100%,sticky:authors.len()>0,below:12pt,align(center,text(size:18pt,weight:"bold",title)))}
    if authors.len()>0 {
      block(width:100%,align(center,authors.map(a=>[
        #a.name#if has(marks(a)) {super(marks(a))}#if a.at("corresponding",default:false){super("*")}
      ]).join([, ],last:[, and ])))
      for (i,u) in addresses.enumerate() {block(width:100%,align(center,[#super(str(i+1)) #u.name]))}
      for a in contacts {block(width:100%,align(center,[*Corresponding Author:* #a.name; #link("mailto:"+a.email,a.email)]))}
      if has(s("author-note")) {s("author-note")}
    }
  }
  let toc-w = if material {3.25in} else {3in}
  let toc-h = if material {1.75in} else {2in}
  let toc-image() = {
    show figure:f=>f.body
    set image(width:toc-w,height:toc-h,fit:"contain")
    align(center,block(width:toc-w,height:toc-h,align(center+horizon,s("toc-graphic"))))
  }
  let main() = {
    front()
    if material and (has(title) or authors.len()>0) and (has(s("abstract")) or has(s("toc-graphic")) or has(s("body"))) {pagebreak(weak:true)}
    if has(s("abstract")) {
      block(width:100%,sticky:true,above:10pt,below:6pt,strong[Abstract])
      s("abstract")
    }
    if has(s("toc-graphic")) {
      block(width:100%,sticky:true,above:10pt,below:6pt,strong[TOC Graphic])
      toc-image()
      counter(figure.where(kind:image)).update(0)
    }
    if meta.keywords_list.len()>0 {block(width:100%,above:7pt,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if material and (has(s("abstract")) or has(s("toc-graphic"))) and has(s("body")) {pagebreak(weak:true)}
  let artwork-node(el) = el.func() in (figure, table) or (el.has("child") and el.child.func() == (context none).func())
  let groups(c, artwork: false) = if not has(c) { () } else {
    c.at("children", default: (c,)).fold(([],), (acc, el) => {
      if el.func() == parbreak { acc + ([],) }
      else if artwork and artwork-node(el) { acc + (el, []) }
      else { acc.slice(0, -1) + (acc.last() + el,) }
    }).filter(has)
  }
  let art-refs(c) = {
    if c.func() == ref { return (c.target,) }
    if c.has("children") { return c.children.map(art-refs).flatten() }
    if c.has("body") { return art-refs(c.body) }
    if c.has("child") { return art-refs(c.child) }
    ()
  }
  let print-narrative() = context {
    let art = ("schemes", "charts", "graphs").map(k => groups(s(k), artwork: true).enumerate().map(((i, c)) => (key:k, index:i, body:c))).flatten()
    let body-length = groups(s("body")).len()
    let methods = if material and has(s("experimental-methods")) { groups([#heading(numbering:none)[Experimental Methods]#s("experimental-methods")]) } else { () }
    let paragraphs = groups(s("body")) + methods
    let found = query(<acs-artwork-position>).map(m => m.value)
    let main-found = query(<acs-main-position>).map(m => m.value)
    let target-first = art.map(chunk => {
      let token = (chunk.key, chunk.index)
      paragraphs.position(paragraph => found.any(m => {
        (m.key, m.index) == token and m.target != none and m.target in art-refs(paragraph) and found.filter(x => x.target == m.target).len() == 1 and m.target not in main-found
      }))
    })
    // Each native artwork gets an independent Scheme/Chart number; the original Figure counter
    // is restored after that element, so an ordinary Figure or a legacy graph remains sequential.
    let put(i, placed) = {
      let chunk = art.at(i)
      let special = chunk.key in ("schemes", "charts")
      let label = if chunk.key == "schemes" { [Scheme] } else if chunk.key == "charts" { [Chart] } else { [Figure] }
      let number = placed.filter(j => art.at(j).key == chunk.key and found.any(m => (m.key, m.index) == (chunk.key, art.at(j).index) and m.image)).len() + 1
      show figure.where(kind:image): set figure(supplement:label, numbering: _ => str(number)) if special
      show figure.where(kind:image): set figure.caption(position:top) if special
      {
        show figure: f => context {
          pdf.artifact([#metadata((key:chunk.key,index:chunk.index,target:f.at("label",default:none),image:f.kind==image))<acs-artwork-position>])
          f
        }
        chunk.body
      }
      if special and found.any(m => (m.key,m.index)==(chunk.key,chunk.index) and m.image) {
        counter(figure.where(kind:image)).update(n=>calc.max(n - 1, 0))
      }
      parbreak()
    }
    let placed = ()
    for (i, paragraph) in paragraphs.enumerate() {
      {
        show figure: f => context {
          if f.has("label") { pdf.artifact([#metadata(f.label)<acs-main-position>]) }
          f
        }
        if i < body-length {
          show heading: h => if material and h.body in ([Experimental Section],[Computational Methods],[Experimental Methods]) { h } else { metadata(h.body) }
          paragraph
        } else { paragraph }
      }
      parbreak()
      for j in range(art.len()).filter(j=>target-first.at(j)==i) {
        put(j, placed)
        placed.push(j)
      }
    }
    for j in range(art.len()).filter(j=>target-first.at(j)==none) {
      put(j, placed)
      placed.push(j)
    }
  }
    print-narrative()
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1): h => {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        h
      }
      let appendix-number(n)=[#numbering("A",counter(heading).get().first()).#n]
      set figure(numbering:appendix-number)
      set math.equation(numbering:n=>[(#appendix-number(n))])
      s("appendix")
    }
    if material and not jpc {section("supporting-note",[Supporting Information])}
    if (not meta.is_blind and has(s("acknowledgements"))) or has(s("ai-declaration")){
      heading(level:1,numbering:none,outlined:false)[Acknowledgments]
      if not meta.is_blind and has(s("acknowledgements")){s("acknowledgements")}
      if has(s("ai-declaration")){
        if not meta.is_blind and has(s("acknowledgements")){parbreak()}
        s("ai-declaration")
      }
    }
    if not meta.is_blind {section("funding",[Funding])}
    if jpc {section("supporting-note",[Supporting Information])}
    section("competing-interests",[Notes])
    section("data-availability",[Data Availability])
    references()
    if part == "main" {
      if has(s("supplementary-information")) {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supporting Information: Not included in this submission — export Document output → Supporting information.]))
      }
      if has(s("supporting-review-only")) {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supporting Information for Review Only: Not included in this submission — export Document output → Supporting information for review only.]))
      }
    }
  }
  let supplement(k,label) = {
    heading(numbering:none,label)
    if has(title) {block(width:100%,text(size:14pt,weight:"bold",title))}
    if authors.len()>0 {block(width:100%,authors.map(a=>a.name).join(", "))}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    s(k)
  }
  if part=="main" or part=="preview" {main()}
  if part=="supporting" or (part=="preview" and has(s("supplementary-information"))) {
    if part=="preview" {pagebreak(weak:true)}
    supplement("supplementary-information",[Supporting Information])
    if part=="supporting" and has(s("supplementary-information")) {references()}
  }
  if part=="review-only" or (part=="preview" and has(s("supporting-review-only"))) {
    if part=="preview" {pagebreak(weak:true)}
    supplement("supporting-review-only",[Supporting Information for Review Only])
    if part=="review-only" and has(s("supporting-review-only")) {references()}
  }
  if part=="toc-graphic" {
    set page(width:toc-w,height:toc-h,margin:0pt,header:none,footer:none,numbering:none)
    toc-image()
  }
}
