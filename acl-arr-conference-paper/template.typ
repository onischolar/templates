#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let au=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:none)
  let groups=au.map(a=>a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup().join("; ")).dedup()
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",columns:2,margin:25mm,numbering:if blind{"1"}else{none},header:none)
  set columns(gutter:6mm)
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:.75em,bottom-edge:.17em)
  set par(justify:true,first-line-indent:(amount:1em,all:false),leading:3.1pt,spacing:3.1pt)
  set heading(numbering:"1.1")
  show heading:set text(font:latin-serif,size:11pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(above:8pt,below:5pt)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set block(above:9pt,below:7pt)
  set math.equation(numbering:"(1)")
  set footnote.entry(clearance:9pt,gap:3pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  show link:set text(fill:rgb("#000099"))
  let cap(f, label)=if f.caption==none{[]}else{context{
    let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
    let data=text(font:latin-serif,size:10pt,[#label #n: #f.caption.body])
    set par(justify:false,first-line-indent:0pt)
    layout(size=>if measure(data,width:size.width).height > 13pt{align(left,data)}else{align(center,data)})
  }}
  show figure.where(kind:table):f=>{
    let contents={align(center,f.body);v(5pt);cap(f,[Table])}
    if f.scope=="parent"{
      pagebreak(weak:true)
      place(top,scope:"parent",float:true,clearance:8pt,block(width:100%,contents))
      place.flush()
    }else{block(breakable:true,width:100%,above:7pt,below:7pt,contents)}
  }
  show figure.where(kind:image,scope:"parent"):f=>{
    place(top,scope:"parent",float:true,clearance:8pt,{
      align(center,f.body);v(5pt);cap(f,[Figure])
    })
    place.flush()
  }
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  show figure.caption:set align(center)
  let front={
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    set par.line(numbering:none)
    v(9pt)
    align(center,text(size:15pt,weight:"bold",top-edge:.9em,bottom-edge:.12em,meta.title))
    v(14pt)
    if blind{align(center,strong[Anonymous ACL submission])}
    else if au.len()>0{
      align(center,grid(columns:calc.min(2,groups.len()),align:center+top,column-gutter:20pt,row-gutter:10pt,
        ..groups.map(unit=>{
          let authors=au.filter(a=>a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup().join("; ")==unit)
          [#strong(authors.map(a=>a.name).join([ and ]))
           #if unit!=""{linebreak();unit}
           #let emails=authors.map(a=>a.at("email",default:"")).filter(e=>e!="").dedup()
           #if emails.len()>0{linebreak();text(font:mono-stack,size:9pt,emails.join(", "))}]
        })))
    }
    v(19pt)
  }
  place(top+left,scope:"parent",float:true,clearance:0pt,block(width:100%,{
    front
    context v(calc.max(0pt,11*13.6pt - measure(front,width:160mm).height))
  }))
  set par.line(numbering:n=>{
      let digits=str(n)
      text(font:latin-sans,size:8pt,fill:luma(167),weight:"bold","0"*calc.max(0,3 - digits.len())+digits)
    },number-clearance:16mm) if blind
    if s("abstract") not in (none,[]){
      align(center,text(size:12pt,weight:"bold")[Abstract])
      block(width:100%,inset:(left:6mm,right:6mm),{
        set text(size:10pt)
        set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
        slots.abstract
      })
    }
    slots.body
    if s("limitations") not in (none,[]){heading(numbering:none,[Limitations]);s("limitations")}
    if s("ethics") not in (none,[]){heading(numbering:none,[Ethical Considerations]);s("ethics")}
    if not blind and s("acknowledgements") not in (none,[]){heading(numbering:none,[Acknowledgments]);s("acknowledgements")}
    if s("bibliography") not in (none,[]){heading(numbering:none,[References]);render-bib(slots.bibliography,size:10pt,leading:3pt,entry-spacing:3pt)}
    if s("sources-of-examples") not in (none,[]){heading(numbering:none,[Sources of Attested Examples]);s("sources-of-examples")}
    if s("appendix") not in (none,[]){counter(heading).update(0);set heading(numbering:"A.1");s("appendix")}
}
