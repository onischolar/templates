#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(left:15mm,right:20mm,top:20mm,bottom:30mm),columns:2,numbering:"1",number-align:bottom+right,header:context{
    if counter(page).get().first()>1 and au.len()>0{
      set text(size:8pt)
      au.map(a=>a.name).join(" and ")
    }
  })
  set columns(gutter:7mm)
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2pt,spacing:5pt,first-line-indent:0pt)
  set heading(numbering:"1.1.")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set text(weight:"regular",size:14.3pt)
  show heading:set block(width:100%,sticky:true,above:15pt,below:8pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:10pt,weight:"bold",style:"italic")
  show heading.where(level:2):set block(above:9pt,below:5pt)
  show heading.where(level:3):set text(size:10pt,weight:"bold")
  show heading.where(level:3):set block(above:9pt,below:5pt)
  show heading.where(level:4):set text(size:10pt,style:"italic")
  show heading.where(level:5):set text(size:10pt,style:"italic")
  set list(marker:[–])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Tab.])
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt)
  show figure.caption:set block(width:100%,sticky:true,above:4pt,below:4pt)
  show:oni-figures.with(layout:p=>{
    let cap=if p.number!=none or p.title!=none{
      block(width:100%,sticky:true,above:4pt,below:4pt,{
        set text(size:9pt)
        set par(first-line-indent:0pt,justify:false)
        if p.number!=none{strong(p.number)}
        if p.number!=none and p.title!=none{[. ]}
        if p.title!=none{p.title}
        if p.translated!=none{parbreak();p.translated}
      })
    }else{none}
    if p.above{cap;p.body}else{p.body;cap}
    if p.note!=none{block(above:3pt,text(size:8pt,p.note))}
    p.footnotes
  })
  set table(align:center+top)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:2pt,justify:false)
  show table.header:set text(weight:"bold")
  let app-eq(i)=[(#numbering("A",counter(heading).get().first())#i)]
  set math.equation(numbering:"(1)",supplement:[Eq.])
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==math.equation and e.numbering!=none{
      let i=counter(math.equation).at(e.location()).first()
      let v=if e.numbering==app-eq{[(#numbering("A",counter(heading).at(e.location()).first())#i)]}else{numbering(e.numbering,i)}
      link(it.target,[Eq. #v])
    }else{it}
  }
  show footnote.entry:set text(size:7pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  let sec(t,k,num:false)=if has(s(k)){
    heading(level:1,numbering:if num{"1.1."}else{none},t)
    s(k)
  }
  place(top,scope:"parent",float:true,{
    set par(first-line-indent:0pt,justify:false,spacing:6pt)
    align(center,text(size:24.7pt,weight:"bold",meta.title))
    if au.len()>0{
      v(12pt)
      align(center,text(size:12pt,{
        let orgs=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
        for (i,a) in au.enumerate(){
          if i>0{if i==au.len()-1{[ and ]}else{[, ]}}
          a.name
          if has(a.at("affiliation",default:"")){super(str(orgs.position(u=>u==a.affiliation)+1))}
        }
      }))
      v(8pt)
      align(center,text(size:8pt,{
        let orgs=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
        for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      }))
    }
    v(12pt)
  })
  if has(s("abstract")){
    block(width:100%,below:7pt,text(size:9pt,weight:"bold",[Abstract — #s("abstract")]))
  }
  if meta.keywords_list.len()>0{
    block(width:100%,below:7pt,text(size:9pt,[#text(weight:"bold",style:"italic",[Keywords — ])#meta.keywords_list.sorted(key:k=>lower(k)).join(", ")]))
  }
  if has(s("introduction")){
    sec([Introduction],"introduction",num:true)
    sec([Related Work],"related-work",num:true)
    sec([Research Methods],"methods",num:true)
    s("body")
  }else{
    s("body")
    sec([Related Work],"related-work",num:true)
    sec([Research Methods],"methods",num:true)
  }
  sec([Results],"results",num:true)
  sec([Discussion],"discussion",num:true)
  sec([Conclusions],"conclusion",num:true)
  sec([Ethics approval],"ethics-approval")
  sec([Data availability],"data-availability")
  if named{
    if has(s("acknowledgements")) or has(s("funding")) or meta.at("funding_status",default:"")=="none"{
      heading(numbering:none,[Acknowledgments])
      s("acknowledgements")
      if has(s("funding")){parbreak();s("funding")}
      else if meta.at("funding_status",default:"")=="none"{parbreak();[The research received no external funding.]}
    }
  }
  let coi=if named{s("competing-interests")}else{s("competing-interests-blind")}
  heading(numbering:none,[Declaration of Conflicting Interests])
  if has(coi){coi}
  else if meta.at("conflict_status",default:"")=="none"{[The authors declare no conflicts of interest.]}
  heading(numbering:none,[Declaration of Generative AI Use])
  let ai=if named{s("ai-declaration")}else{s("ai-declaration-blind")}
  if has(ai){ai}
  else if meta.at("ai_status",default:"")=="none"{[The authors declare that no generative artificial intelligence (AI) tools were used in the preparation of this manuscript, including the text, code, data analysis, figures and translation.]}
  let contrib=if named{s("author-contributions")}else{s("author-contributions-blind")}
  if has(contrib) or (named and au.len()>1){
    heading(numbering:none,[Author Contributions])
    contrib
  }
  if has(s("bibliography")){
    heading(numbering:none,[References])
    {
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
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
    set math.equation(numbering:app-eq)
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    s("appendix")
  }
  if named{
    sec([Author biographies],"author-biographies")
    for a in au{
      block(width:100%,{
        strong(a.name)
        if has(a.at("email",default:"")){parbreak();a.email}
        if has(a.at("orcid",default:"")){parbreak();[ORCID: #a.orcid]}
        if has(a.at("affiliation",default:"")){parbreak();a.affiliation}
      })
    }
  }
}
