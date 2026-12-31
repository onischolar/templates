#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:),slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"us-letter",margin:20mm)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.7pt,spacing:6pt,first-line-indent:0pt)
  set heading(numbering:(..ns)=>if ns.pos().len()==1{none}else{numbering("1.1.",..ns.pos())})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:10pt,below:5pt)
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  show table:set text(size:10pt)
  set table(align:center+top)
  show table:set par(first-line-indent:0pt,leading:2pt)
  set math.equation(numbering:"(1)",supplement:[Eq.])
  show math.equation:set text(size:12pt)
  let sec(t,k)=if has(s(k)){heading(level:1,t);s(k)}
  block(width:100%,below:12pt,{
    set par(justify:false,first-line-indent:0pt)
    strong(meta.title)
    if au.len()>0{
      parbreak()
      let orgs=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
      strong({
        for (i,a) in au.enumerate(){
          if i>0{[, ]}
          a.name
          if has(a.at("affiliation",default:"")){super(str(orgs.position(v=>v==a.affiliation)+1))}
          if a.at("corresponding",default:false){super([\*])}
        }
      })
      for (i,u) in orgs.enumerate(){parbreak();[#super(str(i+1)) #u]}
      for a in au.filter(a=>a.at("corresponding",default:false)){
        if has(a.at("email",default:"")){parbreak();[\* Corresponding author: #a.email]}
      }
    }
  })
  s("abstract")
  if meta.keywords_list.len()>0{
    block(width:100%,above:5pt,below:5pt,[#strong[KEYWORDS:] #meta.keywords_list.sorted(key:k=>lower(k)).join(", ")])
  }
  if has(s("introduction")){
    sec([Introduction],"introduction")
    sec([Methods],"methods")
    s("body")
  }else{
    s("body")
    sec([Methods],"methods")
  }
  sec([Results],"results")
  sec([Discussion],"discussion")
  sec([Conclusions],"conclusion")
  if named{sec([Acknowledgment],"acknowledgements");sec([Funding],"funding")}
  sec([Declaration of AI use],"ai-declaration")
  sec([References],"bibliography")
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
  if named{
    if au.len()>0 or has(s("author-biographies")){heading(level:1,[About the authors])}
    s("author-biographies")
    for a in au{
      block(width:100%,{
        strong(a.name)
        if has(a.at("affiliation",default:"")){parbreak();a.affiliation}
        if has(a.at("email",default:"")){parbreak();[E-mail: #a.email]}
        if has(a.at("orcid",default:"")){parbreak();[ORCID: #a.orcid]}
      })
    }
  }
}
