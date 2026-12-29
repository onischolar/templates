#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let font=("Arial Nova",)+latin-sans
  let heading-font=("Arial Black",)+latin-sans
  let ink=rgb("#1f4e79")
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(left:19.05mm,right:19.05mm,top:15.01mm,bottom:17.52mm),numbering:"1",number-align:bottom+right)
  set text(font:font,size:9pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2.9pt,spacing:14.9pt,first-line-indent:12.5mm)
  set heading(numbering:"1.1.")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(size:9pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:14pt,below:6pt)
  show heading.where(level:1):set text(font:heading-font,fill:ink)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:2):set block(above:10pt,below:5pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  set figure.caption(position:bottom,separator:[. ])
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2.9pt)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:7pt)
  show figure.caption:set align(center)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:3pt)
  show table.header:set text(weight:"bold")
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  let sec(t,k,num:false)=if has(s(k)){
    heading(level:1,numbering:if num{"1.1."}else{none},t)
    s(k)
  }
  let abs()={
    set text(fill:rgb("#00597c"))
    set par(first-line-indent:0pt,justify:true,leading:2.9pt,spacing:4pt)
    if has(s("abstract")){s("abstract")}
    for (k,t) in (("abstract-aims","Aim"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusion","Conclusion")){
      if has(s(k)){parbreak();[#strong(t): #s(k)]}
    }
  }
  block(width:100%,below:18pt,{
    set par(first-line-indent:0pt,justify:false)
    text(font:heading-font,size:22pt,fill:ink,weight:"bold",meta.title)
    if au.len()>0{
      parbreak()
      text(font:("Arial",)+latin-sans,size:12pt,{
        let orgs=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
        for (i,a) in au.enumerate(){
          if i>0{[, ]}
          a.name
          if has(a.at("affiliation",default:"")){super(str(orgs.position(x=>x==a.affiliation)+1))}
        }
      })
    }
  })
  if has(s("abstract")) or ("abstract-aims","abstract-methods","abstract-results","abstract-conclusion").any(k=>has(s(k))) or meta.keywords_list.len()>0{
    grid(columns:(3fr,1fr),gutter:10mm,align:left+top,
      abs(),
      {
        set par(first-line-indent:0pt,justify:false,spacing:3pt,leading:2.9pt)
        if meta.keywords_list.len()>0{
          text(font:heading-font,weight:"bold",[KEYWORDS])
          parbreak()
          for k in meta.keywords_list{[∼ #k];parbreak()}
        }
      }
    )
  }
  if named and au.len()>0{
    v(1fr)
    block(width:100%,above:12pt,{
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:3pt)
      let orgs=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in au.filter(a=>a.at("corresponding",default:false)){
        if has(a.at("email",default:"")){[e-mail: #a.email];parbreak()}
      }
      if has(meta.at("correspondence_address",default:"")){meta.correspondence_address}
    })
  }
  pagebreak(weak:true)
  if has(s("introduction")){
    sec([Introduction],"introduction",num:true)
    sec([Methods],"methods",num:true)
    s("body")
  }else{
    s("body")
    sec([Methods],"methods",num:true)
  }
  sec([Results],"results",num:true)
  sec([Discussion],"discussion",num:true)
  sec([Conclusions],"conclusion",num:true)
  if named{sec([Acknowledgments],"acknowledgements");sec([Funding],"funding")}
  heading(level:1,numbering:none,[Conflict of interest])
  let coi=if named{s("competing-interests")}else{s("competing-interests-blind")}
  if has(coi){coi}
  else if meta.at("conflict_status",default:"")=="none"{[Authors declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}
  if has(s("bibliography")){
    heading(level:1,numbering:none,[References])
    {
      set par(first-line-indent:0pt,leading:2.9pt,spacing:5pt)
      s("bibliography")
    }
  }
  if has(s("appendix")){
    counter(heading).update(0)
    let ap(..ns)=[Appendix #numbering("A.1",..ns.pos())]
    set heading(numbering:ap)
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
}
