#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let slots={
    let out=slots
    for (k,safe) in (("data-availability","data-availability-blind"),) {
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
  set document(title: meta.title, author: a.map(x => x.name),keywords:meta.keywords_list)
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x) = units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering:none,outlined:false,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}else{s("bib_manual")}
    }
  }
  let contact() = {
    if not meta.is_blind {
      let val = g("correspondence")
      if has(val) { block(width:100%,val) }
      if has(s("contact-details")) { s("contact-details");parbreak() }
      let contacts=a.filter(x=>x.at("corresponding",default:false))
      for x in contacts{
        if has(x.at("email",default:"")){block(width:100%,[ *Correspondence:* #x.name, #x.email])}
      }
    }
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:15.6pt,spacing:18pt,justify:false,first-line-indent:0pt)
  show raw: set par.line(numbering:none)
  show figure: set par.line(numbering:none)
  show footnote.entry: set par.line(numbering:none)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(size:11pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:13pt,spacing:13pt,justify:false)
  show figure.caption: set text(size:10pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:10pt)
  show table.cell: set par(leading:13pt,spacing:13pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:13pt)

  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  let part=g("document_part",d:"main")
  if part in ("preview","main") {
    if has(meta.title) {block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
    if a.len()>0 {
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(","))}#if x.at("corresponding",default:false){super("*")}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    if not meta.is_blind{contact()}
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(g("word_count")){block(width:100%,text(size:10pt,[Word count: #g("word_count")]))}
    s("body")
    if not meta.is_blind {sec("funding",[Funding]);sec("author-contributions",[CRediT authorship contribution statement])}
    sec("competing-interests",[Declaration of competing interest])
    sec("data-availability",[Data availability])
    sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies])
    if has(s("appendix")) {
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
          show heading.where(level:1): h=>block(width:100%,above:24pt,below:15.6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
          show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          if starts.len()==0{heading(level:1,[Appendix])}
          pieces.slice(start,stop).join()
        }
      }
    }
    if not meta.is_blind {sec("acknowledgements",[Acknowledgements])}
    bib([References],12pt,15.6pt)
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
    }
  }
  if part=="highlights" or (part=="preview" and has(s("highlights"))) {
    if part=="preview"{pagebreak(weak:true)}
    sec("highlights",[Highlights])
  }
  if part=="graphical-abstract" {
    set page(width:13cm,height:auto,margin:0pt,numbering:none)
    set par(first-line-indent:0pt,justify:false)
    show figure: it=>it.body
    s("graphical-abstract")
  }else if part=="preview" and has(s("graphical-abstract")){
    pagebreak(weak:true)
    sec("graphical-abstract",[Graphical abstract])
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))) {
    if part=="preview"{pagebreak(weak:true)}
    sec("supplementary",[Supplementary material])
    if part=="supplement" and has(s("supplementary")){bib([References],12pt,15.6pt)}
  }
}
