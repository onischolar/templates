#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let short(t)=if t.len()>66{
    let words=t.split(" ")
    let choices=range(1,words.len()+1).filter(i=>words.slice(0,i).join(" ").len()<=63)
    let n=if choices.len()>0{choices.last()}else{0}
    if n>0{words.slice(0,n).join(" ")+"…"}else{t.slice(0,63)+"…"}
  }else{t}
  let run=meta.at("running_title",default:"")
  if not has(run){run=short(meta.title)}
  let authorhead=if au.len()>0{au.map(a=>{
    let parts=a.name.split(" ")
    if parts.len()>1{parts.slice(0,-1).map(w=>if w.len()>0{w.at(0)+"."}else{""}).join(" ")+ " "+parts.last()}else{a.name}
  }).join(", ")}else{""}
  if authorhead.len()>66{authorhead=short(authorhead)}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,header:context{
    let n=counter(page).get().first()
    if n>1{
      set text(size:12pt)
      set par(justify:false,first-line-indent:0pt)
      if calc.odd(n){[#run #h(1fr) #n]}else{[#n #h(1fr) #authorhead]}
      line(length:100%,stroke:.5pt)
    }
  })
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.8pt,spacing:1.8pt,first-line-indent:(amount:5mm,all:true))
  set heading(numbering:(..ns)=>if ns.pos().len()<=2{numbering("1.1.",..ns.pos())})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(width:100%,sticky:true,above:12pt,below:12pt)
  show heading.where(level:1):set block(above:24pt)
  show heading.where(level:1):h=>if h.numbering!=none{upper(h)}else{h}
  show heading.where(level:3):set text(style:"italic")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(justify:false,first-line-indent:0pt,leading:1.5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Tab.])
  show table:set par(first-line-indent:0pt)
  set table(align:left+top,stroke:.5pt)
  show table.cell.where(y:0):set align(center)
  set figure.caption(separator:[. ])
  show figure.caption:c=>context block(width:100%,sticky:c.position==top,above:12pt,below:12pt,{
    set par(justify:false,first-line-indent:0pt,leading:1.8pt)
    if c.kind==table and c.numbering!=none{
      align(right,[#c.supplement #c.counter.display(c.numbering)])
      align(center,c.body)
    }else{align(center,c)}
  })
  set math.equation(numbering:"(1)")
  show math.equation:set text(size:12pt)
  block(width:100%,below:12pt,align(center,{
    set par(justify:false,first-line-indent:0pt)
    [*Scientific Journal of Silesian University of Technology. Series Transport*]
    parbreak()
    [Zeszyty Naukowe Politechniki Śląskiej. Seria Transport]
    parbreak()
    [p-ISSN: 0209-3324; e-ISSN: 2450-1549]
    parbreak()
    [Journal homepage: https://sjsutst.polsl.pl]
    line(length:100%,stroke:.5pt)
  }))
  if au.len()>0{
    block(width:100%,below:36pt,{
      set par(justify:false,first-line-indent:0pt)
      strong(au.map(a=>{
        let info=(a.at("affiliation",default:""),a.at("email",default:"")).filter(has)
        let parts=a.name.split(" ")
        let fullname=if parts.len()>1{parts.slice(0,-1).join(" ")+" "+upper(parts.last())}else{a.name}
        [#fullname#if info.len()>0{footnote([#info.join(", ")#if a.at("corresponding",default:false){[ (corresponding author)]}])}]
      }).join([, ]))
    })
  }
  block(width:100%,below:12pt,{
    set par(justify:false,first-line-indent:0pt,leading:2.1pt)
    text(size:14pt,weight:"bold",upper(meta.title))
  })
  if has(s("abstract")) or meta.keywords_list.len()>0{
    block(width:100%,inset:(left:10mm,right:10mm),{
      set par(justify:true,first-line-indent:(amount:2.5mm,all:true))
      if has(s("abstract")){[*Summary.* #s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join("; ")]}
    })
  }
  if has(s("introduction")){heading([Introduction]);s("introduction")}
  s("body")
  if has(s("conclusion")){heading([Conclusion]);s("conclusion")}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>[Appendix #numbering("A.1",..ns.pos())])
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
  if named and has(s("acknowledgements")){heading(numbering:none,[Acknowledgements]);s("acknowledgements")}
  if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:6.3mm)
  }
}
