#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(width:175mm,height:245mm,margin:(left:22.5mm,right:22.5mm,top:27mm,bottom:26mm),header-ascent:8mm,numbering:"1",number-align:bottom+center,header:context{
    let p=counter(page).get().first()
    if p==1{
      set text(size:8pt)
      align(left,[ECOL CHEM ENG S.])
    }else{
      set text(size:8pt)
      align(center,if calc.even(p) and named and au.len()>0{au.map(a=>a.name).join(", ")}else if has(meta.at("running_title",default:"")){meta.running_title}else{meta.title})
    }
  })
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:6.5mm)
  set heading(numbering:none)
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:10pt,below:6pt)
  show heading.where(level:2):set text(size:10pt)
  show heading.where(level:2):set block(above:8pt,below:5pt)
  show heading.where(level:3):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:3):set block(above:8pt,below:5pt)
  show heading.where(level:4):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:10pt,weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,hanging-indent:9mm,justify:true,leading:2pt)
  show figure.caption:set block(width:100%,sticky:true,above:3pt,below:6pt)
  show figure.where(kind:table):it=>context{
    let p=oni-parts(it)
    if p==none{return it}
    block(width:100%,{
      set text(size:8pt)
      set par(first-line-indent:0pt,justify:false,leading:2pt)
      if p.number!=none or p.title!=none{
        block(width:100%,sticky:true,below:3pt,{
          if p.number!=none{align(right,p.number)}
          if p.title!=none{align(center,p.title)}
          if p.translated!=none{align(center,p.translated)}
        })
      }
      align(center,p.body)
      if p.note!=none{block(above:3pt,p.note)}
      p.footnotes
    })
  }
  set table(align:center+top)
  show table:set text(size:8pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:2pt)
  show table.header:set text(weight:"bold")
  set math.equation(numbering:"(1)")
  show math.equation:set block(above:3pt,below:3pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  let sec(t,k)=if has(s(k)){heading(level:1,t);s(k)}
  if au.len()>0{
    v(54pt)
    block(width:100%,below:24pt,{
      set text(size:10pt)
      set par(first-line-indent:0pt,justify:true)
      for (i,a) in au.enumerate(){
        if i>0{[, ]}
        [#upper(a.name)#if has(a.at("affiliation",default:"")){super(str(i+1))}#if a.at("corresponding",default:false){super([\*])}]
      }
    })
  }
  block(width:100%,below:18pt,align(center,par(justify: false, first-line-indent: 0pt, text(size:12pt,weight:"bold",upper(meta.title)))))
  if has(s("abstract")){
    block(width:100%,below:6pt,{
      set text(size:8pt)
      set par(first-line-indent:0pt,justify:true,leading:2pt)
      [#strong[Abstract:] #s("abstract")]
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,below:24pt,{
      set text(size:8pt)
      set par(first-line-indent:0pt,hanging-indent:14mm,justify:true)
      [#strong[Keywords:] #meta.keywords_list.join(", ")]
    })
  }
  if au.len()>0{
    block(width:100%,below:12pt,{
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:2pt)
      for (i,a) in au.enumerate(){
        if has(a.at("affiliation",default:"")){[#super(str(i+1)) #a.affiliation];parbreak()}
        if has(a.at("orcid",default:"")){[ORCID: #a.orcid];parbreak()}
        if has(a.at("email",default:"")){[#if a.at("corresponding",default:false){[\* ]}e-mail: #a.email];parbreak()}
      }
      for (k,t) in (("contact_phone","Telephone"),("contact_fax","Fax")){
        if has(meta.at(k,default:"")){[#t: #meta.at(k)];parbreak()}
      }
    })
  }
  sec("Introduction","introduction")
  s("body")
  sec("Conclusions","conclusion")
  if named{sec("Acknowledgements","acknowledgements");sec("Funding","funding");sec("Conflicts of interest","competing-interests")}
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
