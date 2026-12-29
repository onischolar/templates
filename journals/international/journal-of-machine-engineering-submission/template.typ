#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(left:20mm,right:19mm,top:30mm,bottom:25mm),numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:13pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:5mm)
  set heading(numbering:"1.1.")
  show heading:set text(size:13pt,weight:"regular")
  show heading:set align(center)
  show heading:set block(width:100%,sticky:true,above:24pt,below:20pt)
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:h=>upper(h)
  show heading.where(level:2):set text(size:10pt)
  show heading.where(level:2):set block(above:16pt,below:13pt)
  show heading.where(level:3):set text(size:10pt,style:"italic")
  show heading.where(level:4):set text(size:10pt,style:"italic")
  set table(align:center+top)
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:2pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt)
  show figure.caption:set align(center)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:6pt)
  set math.equation(numbering:"(1)")
  show math.equation:set text(size:13pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  let sec(t,k,num:false)=if has(s(k)){heading(level:1,numbering:if num{"1.1."}else{none},t);s(k)}
  if meta.keywords_list.len()>0{
    align(right,block(width:50%,{
      set text(size:10pt,style:"italic")
      set par(first-line-indent:0pt,justify:false,leading:2pt)
      lower(meta.keywords_list.join(", "))
    }))
  }
  if au.len()>0{
    block(width:100%,above:16pt,below:16pt,{
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:2pt)
      for a in au{
        a.name
        if has(a.at("affiliation",default:"")){[, #a.affiliation]}
        if has(a.at("email",default:"")){[, #a.email]}
        parbreak()
      }
    })
  }
  block(width:100%,above:22pt,below:26pt,align(center,text(size:13pt,weight:"bold",upper(meta.title))))
  block(width:100%,inset:(left:10mm),below:14pt,{
    set text(size:10pt)
    set par(first-line-indent:0pt,justify:true,leading:2pt,spacing:4pt)
    if has(s("abstract")){s("abstract")}
    for (k,t) in (("abstract-aims","Aim/Purpose"),("abstract-methods","Design/methodology/approach"),("abstract-findings","Findings"),("abstract-implications","Research implications/limitations"),("abstract-originality","Originality/value/contribution")){
      if has(s(k)){parbreak();[#strong(t): #s(k)]}
    }
  })
  sec([Introduction],"introduction",num:true)
  s("body")
  sec([Conclusions],"conclusion",num:true)
  if named{sec([Acknowledgements],"acknowledgements")}
  if has(s("bibliography")){
    heading(numbering:none,[References])
    {
      set text(size:10pt)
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
