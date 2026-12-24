#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:none)
  let units(a)={let raw=authors.map(b=>b.at("affiliation_list",default:())).flatten();a.at("affiliation_list",default:()).map(u=>{let key=u.at("name",default:"");let v=raw.find(x=>x.at("name",default:"")==key and x.at("name_en",default:"") not in ("",none));if v!=none{v.name_en}else{key}}).filter(v=>v not in ("",none)).dedup()}
  let aff=authors.map(units).flatten().dedup()
  let emails=authors.map(a=>a.at("email",default:"")).filter(e=>e!="").dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:17.3mm,top:16.5mm,bottom:26.5mm),columns:2,header:none,footer:none)
  set columns(gutter:4.2mm)
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:.76em,bottom-edge:.16em)
  set par(justify:true,leading:2.8pt,spacing:2.8pt,first-line-indent:(amount:1em,all:false))
  set heading(numbering:"1.1.")
  show heading:set text(font:latin-serif,size:10pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(above:7pt,below:4pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set block(above:9pt,below:6pt)
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set math.equation(numbering:"(1)")
  set footnote.entry(clearance:8pt,gap:3pt)
  show footnote.entry:set text(size:8pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(scope:"parent",placement:auto): f=>{
    let label=if f.kind==table{[Table]}else{[Fig.]}
    let cap=if f.caption==none{[]}else{context{
      set par(justify:false,first-line-indent:0pt)
      align(center,text(size:8pt,[#label #numbering(f.numbering,..f.caption.counter.at(f.location())): #f.caption.body]))
    }}
    if f.kind==table{pagebreak(weak:true)}
    place(top,scope:"parent",float:true,clearance:8pt,block(width:100%,{
      if f.kind==table{cap;v(4pt)}
      align(center,f.body)
      if f.kind!=table{v(4pt);cap}
    }))
    place.flush()
  }
  show figure.caption:set text(size:8pt)
  show figure.caption:set align(center)
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  show table:set text(size:8pt)
  set table(inset:(x:3pt,y:2pt))
  let person(a)={
    let ids=units(a).map(u=>str(aff.position(x=>x==u)+1))
    [#emph(a.name)#if ids.len()>0{super(ids.join(","))}]
  }
  let front={
    set par(justify:false,leading:5pt,first-line-indent:0pt)
    set par.line(numbering:none)
    v(8.5mm)
    align(center,text(size:20pt,weight:"regular",top-edge:.85em,bottom-edge:.15em,meta.title))
    v(10pt)
    if blind{align(center,text(size:12pt,style:"italic")[Anonymous ICME Submission])}
    else{
      if authors.len()>0{align(center,text(size:12pt,authors.map(person).join([, ])))}
      if aff.len()>0{
        v(5pt)
        align(center,text(size:12pt,aff.enumerate().map(((i,u))=>[#super(str(i+1))#h(.25em)#u]).join(linebreak())))
      }
      if emails.len()>0{
        v(3pt)
        align(center,text(size:10pt,emails.map(e=>link("mailto:"+e,e)).join(", ")))
      }
    }
    v(10pt)
  }
  place(top+left,scope:"parent",float:true,clearance:0pt,block(width:100%,front))
  if not blind and s("funding") not in (none,[]){footnote(numbering:n=>[],s("funding"));counter(footnote).update(0)}
  set par.line(numbering:n=>text(font:latin-sans,size:5pt,str(n))) if blind
  if s("abstract") not in (none,[]){
    align(center,text(size:10pt,weight:"bold")[Abstract])
    block(width:100%,below:3pt,{set par(first-line-indent:0pt);slots.abstract})
    if meta.keywords_list.len()>0{parbreak();[*Index Terms—* #meta.keywords_list.join(", ")]}
  }
  slots.body
  if not blind and s("acknowledgements") not in (none,[]){
    heading(numbering:none,[Acknowledgments]);slots.acknowledgements
  }
  if s("bibliography") not in (none,[]){
    heading(numbering:none,[References])
    render-bib(slots.bibliography,size:8pt,leading:2pt,entry-spacing:2pt)
  }
  if s("appendix") not in (none,[]){
    heading(numbering:none,[Appendix])
    counter(heading).update(0)
    set heading(numbering:"A.1.")
    s("appendix")
  }
}
