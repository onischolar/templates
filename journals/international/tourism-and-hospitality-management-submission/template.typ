#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let titlepage=meta.at("export_part",default:"manuscript")=="title-page"
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:16mm,y:20mm))
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.5pt,spacing:11.5pt,first-line-indent:0pt)
  set heading(numbering:(..ns)=>if ns.pos().first()!=0{numbering("1.1.",..ns.pos())})
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(width:100%,sticky:true,above:23pt,below:11.5pt)
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  let special(h)=lower(plain(h.body)) in ("introduction","conclusion","conclusions")
  show heading.where(level:1):h=>{
    if special(h){
      if lower(plain(h.body))=="introduction"{counter(heading).update(0)}
      block(width:100%,sticky:true,above:23pt,below:11.5pt,upper(h.body))
    }else{upper(h)}
  }
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==heading and e.level==1 and special(e){link(r.target,e.body)}else{r}
  }
  show heading.where(level:2):set block(above:17.25pt,below:11.5pt)
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:3):set block(above:11.5pt,below:6pt)
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show heading.where(level:6):set text(weight:"regular",style:"italic")
  set table(align:center+top,stroke:.4pt)
  show table:set text(size:10pt)
  show table:set par(justify:false,leading:1.5pt,spacing:1.5pt)
  set figure.caption(position:top,separator:[: ])
  show figure.caption:set text(size:10pt,weight:"bold")
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:1.5pt)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:4pt)
  show figure.caption:set align(left)
  show: oni-figures.with(layout:p=>{
    let cap=if p.title!=none{
      block(width:100%,sticky:true,above:6pt,below:6pt,align(left,text(size:10pt,weight:"bold",[#if p.number!=none{p.number}: #p.title])))
    }
    p.words
    cap
    p.body
    if p.translated!=none{block(width:100%,above:3pt,text(size:10pt,p.translated))}
    if p.note!=none{block(width:100%,above:4pt,below:6pt,align(left,text(size:8pt,p.note)))}
    p.footnotes
  })
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  let byline()={
    set text(size:8pt)
    set par(justify:false,leading:1.2pt,spacing:4pt)
    for a in au{
      block(width:100%,below:7pt,{
        strong(a.name)
        if a.at("corresponding",default:false){linebreak();[Corresponding author]}
        for k in ("orcid","affiliation","email"){
          if has(a.at(k,default:"")){linebreak();a.at(k)}
        }
      })
    }
    if has(s("author-details")){s("author-details")}
  }
  let abs()={
    set text(size:9pt)
    set par(justify:true,leading:1.35pt,spacing:3pt)
    if has(s("abstract")) or ("purpose","methods","findings","originality").any(k=>has(s("abstract-"+k))){
      block(above:0pt,below:8pt,sticky:true,strong[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,t) in (("purpose","Purpose"),("methods","Methodology/Design/Approach"),("findings","Findings"),("originality","Originality of the research")){
        if has(s("abstract-"+k)){
          [#emph(t) – #s("abstract-"+k)]
          parbreak()
        }
      }
    }
    if meta.keywords_list.len()>0{[*Keywords* #meta.keywords_list.join(", ")]}
  }
  block(width:100%,below:12pt,{
    set par(justify:false,leading:2pt)
    align(left,text(font:("Arial",)+latin-sans,size:14pt,weight:"bold",hyphenate:false,upper(meta.title)))
  })
  if named and (au.len()>0 or has(s("author-details"))){
    grid(columns:(.30fr,.70fr),column-gutter:8pt,align:left+top,
      block(width:100%,inset:4pt,byline()),block(width:100%,inset:4pt,abs()))
  }else{abs()}
  if titlepage{
    if named and has(s("author-biography")){heading(numbering:none,[Author biographies]);s("author-biography")}
  }else{
    if has(s("introduction")){heading(numbering:none,[Introduction]);s("introduction")}
    s("body")
    if has(s("conclusion")){heading(numbering:none,[Conclusion]);s("conclusion")}
    if named and (has(s("acknowledgements")) or has(s("funding"))){
      heading(numbering:none,[Acknowledgements]);s("acknowledgements");s("funding")
    }
    if has(s("ai-declaration")){
      heading(numbering:none,[Declaration of generative AI and AI-assisted technologies in the writing process]);s("ai-declaration")
    }
    if has(s("bibliography")){
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:8pt,leading:1.2pt,entry-spacing:1.2pt,hanging-indent:12.7mm)
    }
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
    if named and has(s("author-biography")){
      heading(numbering:none,[Author biographies]);s("author-biography")
    }
  }
}
