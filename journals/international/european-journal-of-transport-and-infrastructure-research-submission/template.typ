#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults.with(table-align:left)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let part=meta.at("export_part",default:"manuscript")
  let titlepage=part=="title-page"
  let supplement=part=="supplement"
  let font=("Book Antiqua",)+latin-serif
  let aff=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
  let short=meta.at("running_title",default:"")
  let short=if has(short){short}else{
    let w=meta.title.split(" ")
    w.slice(0,calc.min(w.len(),10)).join(" ")+(if w.len()>10{" …"}else{""})
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,header-ascent:11.5pt,header:context{
    if counter(page).get().first()>1 and not titlepage and not supplement{
      set text(font:font,size:9pt)
      set par(justify:false,leading:2.2pt,spacing:2.2pt,first-line-indent:0pt)
      [EJTIR #h(1fr)#counter(page).display("1")]
      if named and au.len()>0{
        parbreak()
        if au.len()>3{[#au.first().name.split(" ").last() et al.]}else{au.map(a=>a.name.split(" ").last()).join(", ")}
      }
      parbreak()
      short
    }
  })
  set text(font:font,size:10.5pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2.5pt,spacing:6pt,first-line-indent:0pt)
  set heading(numbering:(..ns)=>if ns.pos().len() < 3{numbering("1.1",..ns.pos())})
  show heading:set text(font:font,size:14pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:18pt,below:6pt)
  show heading:set par(first-line-indent:0pt,leading:2pt,justify:false)
  show heading.where(level:2):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:2):set block(above:12pt,below:6pt)
  show heading.where(level:3):set text(size:10.5pt,style:"italic",weight:"regular")
  show heading.where(level:3):set block(above:12pt,below:6pt,inset:(left:5mm))
  show heading.where(level:4):set text(size:10.5pt,style:"italic",weight:"regular")
  show heading.where(level:5):set text(size:10.5pt,style:"italic",weight:"regular")
  show heading.where(level:6):set text(size:10.5pt,style:"italic",weight:"regular")
  set list(indent:6.3mm,body-indent:6.4mm,marker:([•],[○]))
  set enum(indent:6.3mm,body-indent:6.4mm)
  set table(align:left+top,stroke:(x:none,y:.4pt))
  show table:set text(size:9pt)
  show table:set par(justify:false,leading:1.35pt,spacing:1.35pt)
  show figure.where(kind:table):set align(left)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2.5pt)
  show figure.caption:it=>context block(width:100%,sticky:it.position==top,above:4pt,below:4pt,align(left,{
    if it.kind==table{strong(it)}else{
      if it.numbering!=none{[#emph[#it.supplement #it.counter.display(it.numbering).] #it.body]}else{it.body}
    }
  }))
  set math.equation(numbering:"(1)")
  show math.equation:set text(size:10.5pt)
  show math.equation.where(block:true):set align(left)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
  let section-head(t)={
    show heading:set text(size:12pt,weight:"regular",style:"italic")
    show heading:set block(above:12pt,below:6pt)
    heading(numbering:none,t)
  }
  let sec(t,k,mandatory:false)=if mandatory or has(s(k)){
    section-head(t)
    set text(size:10pt)
    set par(leading:1.5pt,spacing:1.5pt)
    s(k)
  }
  let coi(k)={
    section-head([Conflict Of Interest (COI)])
    set text(size:10pt)
    set par(leading:1.5pt,spacing:1.5pt)
    if has(s(k)){s(k)}else if meta.at("conflict_status",default:"unspecified")=="none"{[There is no conflict of interest.]}
  }
  let byline()=if au.len()>0{
    block(width:100%,below:5pt,align(left,text(size:10pt,{
      au.map(a=>{
        let v=a.at("affiliation",default:"")
        [#a.name#if has(v){super(str(aff.position(x=>x==v)+1))}#if a.at("corresponding",default:false){super([\*])}#if has(a.at("orcid",default:"")){[ (#a.orcid)]}]
      }).join(", ")
    })))
    {
      set text(size:9pt)
      set par(leading:1.35pt,spacing:1.35pt,justify:false)
      for (i,v) in aff.enumerate(){[#super(str(i+1))#v];parbreak()}
      for a in au.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))){[#super([\*]) #a.email];parbreak()}
    }
  }
  let title()={
    block(width:100%,below:7pt,align(center,text(size:72pt,weight:"regular")[EJTIR]))
    block(width:100%,below:6pt,text(size:9pt)[ISSN: 1567-7141])
    if has(meta.at("article_type",default:"")){align(right,text(size:9pt,meta.article_type))}
    block(width:100%,above:10pt,below:10pt,align(center,text(size:16pt,meta.title)))
    if named{byline()}
    if has(s("abstract")) or meta.keywords_list.len()>0{
      grid(columns:(.30fr,.70fr),column-gutter:11pt,align:left+top,
        block(width:100%,{
          set text(size:10pt)
          set par(justify:false,spacing:3pt)
          if meta.keywords_list.len()>0{strong[Keywords];parbreak();for k in meta.keywords_list{k;linebreak()}}
        }),
        block(width:100%,{
          if has(s("abstract")){heading(numbering:none,[Abstract]);s("abstract")}
        }))
    }
  }
  let appendices()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len() < 3{[Appendix #numbering("A.1",..ns.pos())]})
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
  if titlepage{
    title()
    if named{
      sec([Funding (or Grant)],"funding")
      sec([Contributor Statement],"author-contributions")
      sec([Acknowledgements],"acknowledgements")
      sec([Suggested reviewers],"suggested-reviewers")
      coi("competing-interests")
    }
    sec([Data/Software Access Statement],"data-availability")
    sec([Use of AI],"ai-declaration")
  }else if supplement{
    block(width:100%,below:12pt,text(size:16pt,weight:"bold")[Supplementary materials: #meta.title])
    if has(s("supplement-statement")){s("supplement-statement")}
    if has(s("supplement")){s("supplement")}
  }else{
    title()
    set page(margin:(top:27mm,bottom:25mm,left:25mm,right:25mm)) if has(s("body")) or has(s("introduction")) or has(s("conclusion"))
    if has(s("introduction")){heading([Introduction]);s("introduction")}
    s("body")
    if has(s("conclusion")){heading([Conclusion]);s("conclusion")}
    if named{sec([Funding (or Grant)],"funding")}
    sec([Data/Software Access Statement],"data-availability")
    if named{sec([Contributor Statement],"author-contributions")}
    sec([Use of AI],"ai-declaration")
    if named{sec([Acknowledgements],"acknowledgements")}
    if named{coi("competing-interests")}else{coi("blind-competing-interests")}
    sec([Notes],"notes")
    if has(s("bibliography")){
      section-head([References])
      render-bib(s("bibliography"),size:10pt,leading:2.4pt,entry-spacing:6pt,hanging-indent:10mm)
    }
    appendices()
    if has(s("supplement")) or has(s("supplement-statement")){
      block(width:100%,above:12pt,[Supplementary materials are available under Export part → Supplementary materials.])
    }
    if named and has(s("suggested-reviewers")){
      block(width:100%,above:12pt,[Suggested reviewers are included in Export part → Title page.])
    }
  }
}
