#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let edition=meta.at("conference_year",default:"2027")
  set document(title:meta.title,author:au.map(a=>a.name))
  let header-title=(if has(edition){edition+" "}else{""})+"IEEE International Symposium on Sensorless Control for Electrical Drives (SLED"+(if has(edition){" "+edition}else{""})+") – Digest"
  set page(paper:"us-letter",margin:1in,header-ascent:24pt,header:{
    set par(justify:false,first-line-indent:0pt,leading:0pt,spacing:0pt)
    align(center,text(size:9pt,style:"italic",header-title))
    v(5pt)
    line(length:100%,stroke:.75pt)
  },footer-descent:30pt,footer:context align(center,text(size:11pt,[Page #counter(page).display() of #counter(page).final().first()])))
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:7.25pt,spacing:7.25pt,first-line-indent:(amount:14.2pt,all:true))
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:7.25pt)
  show heading:set block(width:100%,sticky:true,above:19.25pt,below:6pt)
  show heading.where(level:3):set text(size:10pt,weight:"bold")
  show heading.where(level:4):set text(size:10pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.form=="normal" and r.supplement==auto{
      link(r.target,numbering(e.numbering,..counter(math.equation).at(e.location())))
    }else{r}
  }
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:10pt,weight:"regular")
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:1.5pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,above:10pt,below:4pt,align(center,c))
  set table(align:center+top)
  show table:set text(size:10pt)
  show table:set par(justify:false,first-line-indent:0pt,leading:1.5pt)
  block(width:100%,below:12pt,align(center,{
    set par(justify:false,first-line-indent:0pt,leading:3pt)
    text(size:16pt,weight:"bold",hyphenate:false,meta.title)
  }))
  // Anonymity is controlled by the software, not by the export part.
  if au.len()>0{
    block(width:100%,below:12pt,align(center,{
      set par(justify:false,first-line-indent:0pt,leading:2pt)
      au.map(a=>a.name).join(", ")
      for a in au{
        if has(a.at("affiliation",default:"")){parbreak();a.affiliation}
        if has(a.at("email",default:"")){[; #a.email]}
      }
    }))
  }
  if has(s("abstract")){
    block(width:100%,below:6pt,{
      [#strong([Abstract:]) #s("abstract")]
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,below:6pt,{
      set par(first-line-indent:0pt,justify:false)
      [#strong([Keywords:]) #meta.keywords_list.join(", ")]
    })
  }
  if has(s("introduction")){heading([Introduction]);s("introduction")}
  s("body")
  if has(s("conclusion")){heading([Conclusions and Future Work]);s("conclusion")}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1")
    let n(i)=[#numbering("A",counter(heading).get().first())#i]
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:i=>[(#n(i))])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    s("appendix")
  }
  if named and (has(s("acknowledgements")) or has(s("funding"))){
    heading(numbering:none,[Acknowledgements])
    s("acknowledgements")
    s("funding")
  }
  if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:2pt,hanging-indent:4.4mm)
  }
}
