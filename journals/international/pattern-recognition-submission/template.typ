#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let slots={
    let out=slots
    for (k,safe) in (("competing-interests","competing-interests-blind"), ("data-availability","data-availability-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = meta.title
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x) = units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let enname(x) = if has(x.at("name_en", default: "")) { x.name_en } else { x.name }
  let enunit(x) = if has(x.at("name_en", default: "")) { x.name_en } else { x.name }
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) {
      heading(numbering:none,outlined:false,level:1,label)
      render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)
    }
  }
  let contact() = {
    if not meta.is_blind {
      let val = g("correspondence")
      if has(val) { block(width:100%,val) }
      if has(s("contact-details")) { s("contact-details");parbreak() }
      for x in a {
        if has(x.at("email", default:"")) {
          block(width:100%,x.email)
        }
      }
    }
  }
  set page(paper:"a4",margin:(top:43mm,right:48mm,bottom:43mm,left:48mm),numbering:"1",number-align:center)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,top-edge:.85em,bottom-edge:-.15em)
  let pitch=if g("line_spacing",d:"one-and-half")=="double" {23pt}else{17.25pt}
  set par(leading:pitch - 10pt,spacing:pitch - 10pt,justify:true,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:pitch,below:pitch - 10pt,sticky:true)
  show heading.where(level:2):set text(size:10pt,style:"italic")
  show heading.where(level:3):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption: set text(size:8pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:10pt)
  show table.cell: set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)

  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  let part=g("document_part",d:"preview")
  let main-content() = {
    if has(meta.title) {block(width:100%,below:10pt,text(weight:"bold",size:14pt,meta.title))}
    if a.len()>0 {
      block(width:100%,below:8pt,text(size:8pt,a.map(x=>[#x.name#if has(marks(x)){super(units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(","))} ]).join(", ")))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:8pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    if not meta.is_blind { text(size:8pt,contact()) }
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(g("word_count")){block(width:100%,text(size:10pt,[Word count: #g("word_count")]))}
    s("body")
    if not meta.is_blind {sec("funding",[Funding]);sec("author-contributions",[CRediT authorship contribution statement])}
    sec("competing-interests",[Declaration of competing interest])
    sec("data-availability",[Data availability])
    sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies])
    if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
    if has(s("appendix")) { context {
      let saved-headings = counter(heading).get()
      let saved-images = counter(figure.where(kind: image)).get().first()
      let saved-tables = counter(figure.where(kind: table)).get().first()
      let saved-equations = counter(math.equation).get().first()
      let ap=s("appendix")
      let pieces=if ap.has("children"){ap.children}else{(ap,)}
      let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,starts.len())) {
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{starts.at(i)}
        let stop=starts.at(i+1,default:pieces.len())
        counter(heading).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1): h=>block(width:100%,above:pitch,below:pitch - 10pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
          show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          if starts.len()==0{heading(level:1,[Appendix])}
          pieces.slice(start,stop).join()
        }
      }
      counter(figure.where(kind: image)).update(saved-images)
      counter(figure.where(kind: table)).update(saved-tables)
      counter(math.equation).update(saved-equations)
      counter(heading).update(saved-headings)
    } }
    bib([References],10pt,pitch - 10pt)
    if not meta.is_blind {sec("author-biographies",[Author biographies])}
  }
  if part in ("preview","main") { main-content() }
  if part == "main" {
    if has(s("highlights")) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Highlights: Not included in this submission — export Document output → Highlights.]))
    }
    if has(s("graphical-abstract")) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Graphical abstract: Not included in this submission — export Document output → Graphical abstract.]))
    }
    if has(s("supplementary")) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supplementary material: Not included in this submission — export Document output → Supplementary material.]))
    }
    if has(s("figure-legends")) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Separate figure captions: Not included in this submission — export Document output → Separate figure captions.]))
    }
    if has(s("figures")) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Separate figures: Not included in this submission — export Document output → Separate figures.]))
    }
  }
  if part=="highlights" or (part=="preview" and has(s("highlights"))) {
    if part=="preview"{pagebreak(weak:true)}
    sec("highlights",[Highlights])
  }
  if part=="graphical-abstract" or (part=="preview" and has(s("graphical-abstract"))) {
    if part=="preview"{pagebreak(weak:true)}
    sec("graphical-abstract",[Graphical abstract])
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))) {
    if part=="preview"{pagebreak(weak:true)}
    sec("supplementary",[Supplementary material])
    if part=="supplement" and has(s("supplementary")) {bib([References],10pt,pitch - 10pt)}
  }
  let art-record(f) = context {
    let p = oni-parts(f)
    let number = if f.numbering == none { none } else { numbering(f.numbering, f.counter.at(f.location()).first()) }
    let body = if p == none { f.body } else { p.body }
    let title = if p == none { if f.caption!=none{f.caption.body}else{none} } else { p.title }
    let translation = if p == none { none } else { p.translated }
    let note = if p == none { none } else { p.note }
    let notes = if p == none { none } else { p.footnotes }
    pdf.artifact([#metadata((number:number,supplement:f.supplement,body:body,title:title,translation:translation,note:note,notes:notes))<separate-art>])
  }
  if part in ("figure-captions","figures") {
    set footnote.entry(separator:none)
    show footnote.entry:e=>context if not query(<source-note>).any(m=>m.value==e.note.location()){e}
    {
      show figure:f=>if f.kind==image{art-record(f)}
      show table:none
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact({
        main-content()
        s("figures")
      })
    }
    context {
      let items = query(<separate-art>).map(m=>m.value)
      if part=="figure-captions" and (items.len()>0 or has(s("figure-legends"))) {
        heading(numbering:none,outlined:false)[Figure captions]
      }
      for (i,item) in items.enumerate() {
        if part=="figures"{
          if i>0 { pagebreak(weak:true) }
          align(center,item.body)
        }
        block(width:100%,above:6pt,below:6pt,{
          set text(size:8pt)
          set par(leading:3pt,spacing:3pt)
          if item.number!=none { [#item.supplement #item.number. ] }
          if item.title!=none { item.title }
          if item.translation!=none { parbreak(); item.translation }
          if item.note!=none { parbreak(); item.note }
          if item.notes!=none { item.notes }
        })
      }
      if part=="figure-captions"{s("figure-legends")}
    }
  } else if part=="preview" {
    if has(s("figure-legends")){
      pagebreak(weak:true)
      sec("figure-legends",[Figure captions])
    }
    if has(s("figures")){
      pagebreak(weak:true)
      s("figures")
    }
  }
}
