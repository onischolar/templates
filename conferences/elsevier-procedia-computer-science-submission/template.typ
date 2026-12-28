#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:[])
  let has(x) = x not in (none, "", [], [ ])
  let authors = if meta.is_blind {()} else {meta.authors}
  let affiliations(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let units=authors.map(affiliations).flatten().dedup()
  let names = authors.map(a=>a.name)
  let contact(a) = a.at("email",default:"")
  set document(title:if has(meta.title){meta.title}else{"Untitled manuscript"},author:names)
  let sec(name,content) = {
    if has(content) {
      heading(level:1,numbering:none,name)
      content
    }
  }
  let bib(size:10pt,leading:2pt,hang:1.5em) = {
    if has(s("bibliography")){
      heading(level:1,numbering:none)[References]
      render-bib(s("bibliography"),size:size,leading:leading,entry-spacing:leading,hanging-indent:hang)
    }
  }
  let compact(content) = {
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    content
  }

  let volume=g("volume_line",d:"Procedia Computer Science")
  set page(width:544.25pt,height:742.75pt,margin:(left:36.8pt,right:36.8pt,top:44pt,bottom:62pt),
    header:context if here().page()>1{align(center,text(size:8pt,style:"italic",[ #if authors.len()>0{authors.first().name} / #volume]))},
    footer:context if here().page()>1{align(right,counter(page).display("1"))})

  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12pt,all:true),leading:2pt,spacing:2pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:10pt)
  show heading:set block(above:10pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:8pt)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:2pt,y:3pt))
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)):set text(weight:"regular",style:"italic")
  show table:set text(size:8pt)
  show figure.caption: cap=>block(width:100%,layout(size=>{
    if cap.kind==table{align(left,cap)}
    else if measure(cap,width:size.width).height<=measure([X],width:size.width).height+0.5pt{align(center,cap)}
    else{align(left,cap)}
  }))

  block(width:100%,below:10pt,align(center,text(font:("Arial",)+latin-sans,size:9pt)[Available online at www.sciencedirect.com]))
  block(width:100%,below:7pt,align(center,text(size:16.5pt,font:("Calibri",)+latin-sans)[ScienceDirect]))
  block(width:100%,below:12pt,align(center,text(size:8pt,volume)))
  line(length:100%,stroke:0.5pt)
  if g("event_name")!=""{block(width:100%,above:12pt,below:10pt,align(center,text(size:12pt,g("event_name"))))}
  if has(meta.title){block(width:100%,above:12pt,below:8pt,align(center,text(size:17pt,meta.title)))}
  if authors.len()>0{
    let mk(a)=affiliations(a).map(u=>numbering("a",units.position(x=>x==u)+1)).join(",")
    block(width:100%,below:8pt,align(center,text(size:13pt,authors.map(a=>[#a.name#if mk(a)!=""{super(mk(a))}]).join(", "))))
    for (i,u) in units.enumerate(){align(center,text(size:8pt,style:"italic",[#super(numbering("a",i+1)) #u]))}
  }
  if has(s("abstract")){
    block(width:100%,above:20pt,below:8pt,{
      line(length:100%,stroke:0.5pt)
      set text(size:9pt)
      set par(first-line-indent:0pt,spacing:3pt,leading:2pt)
      block(sticky:true,strong([Abstract]))
      s("abstract")
    })
  }
  if g("rights_line")!=""{block(width:100%,text(size:9pt,g("rights_line")))}
  if meta.keywords_list.len()>0{block(width:100%,above:8pt,below:12pt,text(size:8pt,[#emph([Keywords:]) #meta.keywords_list.join("; ")]))}
  line(length:100%,stroke:0.5pt)
  for a in authors.filter(a=>contact(a)!=""){block(text(size:8pt,[#a.name: #contact(a)]))}
  let body=slots.body
  if has(s("nomenclature")){
    let box-content=block(width:100%,stroke:.5pt,inset:6pt,above:8pt,below:8pt,{
      set par(first-line-indent:0pt)
      strong([Nomenclature]);parbreak()
      s("nomenclature")
    })
    let pieces=if body.func()==[].func(){body.children}else{(body,)}
    let first=pieces.position(x=>x.func()==heading and x.at("depth",default:1)==1)
    let start=if first==none{0}else{calc.min(first+1,pieces.len())}
    let content-start=range(start,pieces.len()).find(i=>{
      let p=pieces.at(i)
      p.func()==text and p.text not in (""," ")
    })
    let cut=if content-start==none{none}else{range(content-start+1,pieces.len()).find(i=>pieces.at(i).func()==parbreak)}
    if cut==none{box-content;body}
    else{pieces.slice(0,cut+1).join();box-content;pieces.slice(cut+1).join()}
  }else{body}
  if not meta.is_blind{sec([Acknowledgements],s("acknowledgements"))}
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1")
    show heading.where(level:1):set heading(supplement:[Appendix])
    s("appendix")
  }

  bib(size:8pt,leading:2pt)
}
