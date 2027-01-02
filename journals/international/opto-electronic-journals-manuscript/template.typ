#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:))={
  let named=not meta.is_blind
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,[],[ ],"",())
  let part=m("document_part",d:"initial")
  let kind=m("article_type",d:"research")
  let authors=if named{meta.authors}else{()}
  let cambria=("Cambria",) + latin-serif
  let calibri=("Calibri",) + latin-sans
  let arial=("Arial",) + latin-sans
  let blue=rgb("#1f497d")
  let affs(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let places=authors.map(affs).flatten().dedup()
  let equal=authors.filter(a=>a.at("equal_contribution",default:false))
  let marks(a)=affs(a).map(u=>str(places.position(x=>x==u)+1)).join(",")+if a.at("corresponding",default:false){"*"}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(x:20mm,top:22mm,bottom:25mm))
  set text(font:latin-serif,size:10pt,top-edge:.85em,bottom-edge:-.15em,lang:meta.lang_code)
  set par(leading:19.5pt,spacing:19.5pt,first-line-indent:(amount:10pt,all:false),justify:true)
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:9pt,below:7pt,sticky:true)
  show heading.where(level:1):set text(font:arial,size:14pt,weight:"regular",fill:blue)
  show heading.where(level:1):set par(leading:16pt)
  show heading.where(level:2):set text(font:arial,size:10pt,weight:"bold")
  show heading.where(level:2):set par(leading:8pt)
  show heading.where(level:3):set text(font:latin-serif,size:10pt,weight:"regular")
  show heading.where(level:4):set text(font:latin-serif,size:10pt,style:"italic")
  set math.equation(numbering:"(1)",supplement:[Eq.])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:latin-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set block(above:5pt,below:5pt)
  show figure.caption: it=>context {
    let prefix=if it.numbering==none{[]}else{strong([#it.supplement #it.counter.display(it.numbering) | ])}
    block(width:100%,sticky:it.kind==table,[#prefix#if it.body!=none{it.body}])
  }
  set table(inset:(x:5pt,y:3pt),stroke:(_,y)=>(top:if y==0{.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table:t=>block(breakable:true,stroke:(bottom:.5pt),t)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:8pt)
  show raw:set text(font:mono-stack,size:9pt)
  show raw.where(block:true):oni-raw-block
  show quote.where(block:true):it=>block(inset:(x:2em),{it.body;if it.attribution!=none{align(right,[— #it.attribution])}})
  show footnote.entry:f=>context {if not query(<oej-table-note>).any(n=>n.value.loc==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("oej-notes").update(0)
    {show footnote:f=>{counter("oej-notes").step();context{let mark=numbering("a",counter("oej-notes").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<oej-table-note>]}};body}
    context {for n in query(selector(<oej-table-note>).after(start).before(here())){block(width:100%,above:3pt,text(size:8pt,[#super(n.value.mark) #n.value.body]))}}
  }
  show:oni-figures.with(layout:p=>{if p.kind==table{p.words;p.captions;table-body(p.body);if p.note!=none{block(width:100%,above:3pt,text(size:8pt,p.note))};p.footnotes}else{oni-figure-layout(p)}})
  let sec(k,label,with-number:false)=if has(s(k)){heading(numbering:if with-number{"1.1"}else{none},label);s(k)}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    set text(font:arial,size:7.5pt)
    set par(first-line-indent:0pt,justify:false,leading:14.6pt,spacing:0pt)
    if has(s("bibliography")){render-bib(s("bibliography"),size:7.5pt,leading:14.6pt,entry-spacing:0pt,hanging-indent:17.25pt)}else{s("bib_manual")}
  }
  let toc()={
    if has(s("graphical-abstract")){
      {set figure(numbering:none);s("graphical-abstract")}
      if has(s("toc-caption")){block(above:6pt,s("toc-caption"))}
      if has(s("ai-toc")){block(above:6pt,s("ai-toc"))}
    }else{
      if has(s("toc-caption")){s("toc-caption")}
      if has(s("ai-toc")){s("ai-toc")}
    }
  }
  let supplement()={sec("supplementary",[Supplementary information])}
  let declaration(label,items)=if items.any(has){
    block(above:7pt,below:2pt,text(font:arial,size:10pt,weight:"regular",label))
    set text(size:7.5pt)
    set par(first-line-indent:0pt,leading:14.6pt,spacing:3pt,justify:true)
    for item in items{if has(item){item;parbreak()}}
  }
  let author-info()=if named and (authors.len()>0 or has(s("author-note")) or has(s("contact-details")) or has(s("biography")) or has(m("title_note"))){
    block(above:8pt,below:2pt,text(size:13pt,weight:"bold",[Authors:]))
    set text(size:7.5pt)
    set par(first-line-indent:0pt,leading:14.6pt,spacing:3pt,justify:false)
    for a in authors {
      let email=a.at("email",default:"")
      let orcid=a.at("orcid",default:"")
      let address=a.at("present_address",default:"")
      let note=a.at("note",default:"")
      if has(email) or has(orcid) or has(address) or has(note){
        block([#a.name#if a.at("corresponding",default:false){[ (corresponding author)]}#if has(email){[; E-mail: #email]}#if has(orcid){[; ORCID: #orcid]}])
        if has(address){block([Present address: #address])}
        if has(note){block(note)}
      }
    }
    if equal.len()>1 {block([#equal.map(a=>a.name).join(", ",last:" and ") contributed equally.])}else if equal.len()==1{block([Equal contribution: #equal.first().name.])}
    if has(m("title_note")){block(m("title_note"))}
    s("author-note")
    s("contact-details")
    s("biography")
  }
  if part=="toc"{
    set page(width:17.24cm,height:auto,margin:1cm,numbering:none)
    set par(first-line-indent:0pt,leading:3pt,spacing:6pt,justify:false)
    toc()
    return
  }
  if part=="supplement"{supplement();bib();return}
  if part=="cover"{if named{sec("cover-letter",[Cover letter])};return}
  if part=="response"{if named{sec("reviewer-response",[Response to reviewers]);bib()};return}
  block(width:100%,above:7.35pt,below:7.35pt,{
    set text(font:cambria,size:18pt,fill:blue)
    set par(first-line-indent:0pt,leading:22pt,justify:false)
    meta.title
  })
  if authors.len()>0{
    block(width:100%,inset:(x:0pt),above:7.35pt,below:4.4pt,{
      set text(font:cambria,size:12pt)
      set par(first-line-indent:0pt,leading:18pt,justify:false)
      authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}]).join(", ")
    })
    block(width:100%,inset:(x:0pt),above:4.4pt,below:5pt,{
      set text(font:calibri,size:9pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:false)
      for (i,u) in places.enumerate(){[#super(str(i+1)) #u];linebreak()}
    })
  }
  if has(s("abstract")) or meta.keywords_list.len()>0{
    block(width:100%,inset:(x:0pt),above:4.4pt,below:10pt,{
      set text(font:calibri,size:9pt,fill:black)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      if has(s("abstract")){[#strong[Abstract]: #s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#strong[Keywords]: #meta.keywords_list.join("; ")]}
    })
  }
  let body=s("body")
  let ai=s("ai-methods")
  if has(ai){
    let nodes=if body.has("children"){body.children}else{(body,)}
    let plain(t)=if t.func()==text{t.text}else if t.has("children"){t.children.map(x=>plain(x)).join()}else if t.has("body"){plain(t.body)}else{""}
    let method-found=false
    let inserted=false
    for n in nodes{
      if n.func()==heading and n.at("depth",default:n.at("level",default:1))==1{
        if method-found and not inserted{parbreak();ai;parbreak();inserted=true}
        if lower(plain(n.body)) in ("method","methods","methodology","materials and methods","methods and materials","research methodology"){method-found=true}
      }
      n
    }
    if method-found and not inserted{parbreak();ai}
    if not method-found{heading(numbering:none)[Use of artificial intelligence in methodology];ai}
  }else{body}
  sec("outlook",if kind in ("review","perspective","tutorial","roadmap"){[Outlook, challenges and future directions]}else{[Outlook]},with-number:true)
  sec("conclusions",[Conclusions],with-number:true)
  sec("figures",[Figures])
  sec("tables",[Tables])
  if has(s("appendix")){heading(numbering:none)[Appendix];s("appendix")}
  bib()
  if named {declaration([Acknowledgements],(s("acknowledgements"),s("funding"),s("ai-acknowledgements")));declaration([Author contributions],(s("author-contributions"),))}
  declaration([Competing interests],(if named{s("competing-interests")}else{s("competing-interests-blind")},))
  declaration([Data availability],(if named{s("data-availability")}else{s("data-availability-blind")},))
  declaration([Supplementary information],(s("supplementary-information"),))
  if part!="complete" and has(s("supplementary")){block(above:5pt,text(size:7.5pt,[Supplementary material is supplied separately.]))}
  author-info()
  if part in ("initial","complete") and (has(s("graphical-abstract")) or has(s("toc-caption")) or has(s("ai-toc"))){
    heading(numbering:none)[Table of Contents (TOC)]
    toc()
  }else if has(s("graphical-abstract")) or has(s("toc-caption")) or has(s("ai-toc")){block(above:6pt,[The TOC figure and its caption are supplied separately.])}
  if part=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);supplement()}
    if named and has(s("cover-letter")){pagebreak(weak:true);sec("cover-letter",[Cover letter])}
    if named and has(s("reviewer-response")){pagebreak(weak:true);sec("reviewer-response",[Response to reviewers])}
  }else{
    if named and has(s("cover-letter")){block([The cover letter is supplied separately.])}
    if named and has(s("reviewer-response")){block([The response to reviewers is supplied separately.])}
  }
}
