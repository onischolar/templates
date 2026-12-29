#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let font=("Calibri",)+latin-sans
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(top:50mm,bottom:35mm,left:35mm,right:35mm),header-ascent:10mm,header:context{
    let p=counter(page).get().first()
    set text(font:font,size:10pt)
    if p==1{
      align(left,[Bulletin of the Transilvania University of Brașov\ Series I: Engineering Sciences])
    }else{
      let ttl=if has(meta.at("running_title",default:"")){meta.running_title}else{meta.title}
      let words=ttl.split(" ")
      let n=words.len()
      while n > 1 and measure(text(size:10pt,words.slice(0,n).join(" "))).width > 115mm {n -= 1}
      let head-title=words.slice(0,n).join(" ") + (if n < words.len() {"…"} else {""})
      if calc.even(p){grid(columns:(auto,1fr),str(p),align(right,[Bulletin • Series I]))}else{grid(columns:(1fr,auto),head-title,str(p))}
      line(length:100%,stroke:.1mm)
    }
  })
  set text(font:font,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2.7pt,spacing:2.7pt,first-line-indent:3mm)
  set heading(numbering:"1.1.")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,hanging-indent:4mm)
  show heading:set block(sticky:true,above:11pt,below:11pt)
  show heading.where(level:2):set par(hanging-indent:7mm)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption:set block(width:100%,sticky:true,above:6pt,below:6pt)
  show:oni-figures.with(layout:p=>{
    set par(first-line-indent:0pt,justify:false)
    let cap=block(width:100%,above:6pt,below:6pt,sticky:true,{
      set text(size:11pt)
      if p.above{
        grid(columns:(1fr,auto),align:center+top,if p.title!=none{emph(p.title)}else{[]},if p.number!=none{p.number}else{[]})
      }else{
        align(center,[#p.number#if p.number!=none and p.title!=none{[. ]}#if p.title!=none{emph(p.title)}])
      }
      if p.translated!=none{align(center,p.translated)}
    })
    if p.above{cap;p.body}else{p.body;cap}
    if p.note!=none{block(above:3pt,p.note)}
    p.footnotes
  })
  let app-num(i)=[#numbering("A",counter(heading).get().first())#i]
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==figure and e.kind==image and e.numbering!=none{
      let i=e.counter.at(e.location()).first()
      let n=if e.numbering==app-num{[#numbering("A",counter(heading).at(e.location()).first())#i]}else{numbering(e.numbering,i)}
      link(it.target,[Figure #n])
    }else{it}
  }
  show table:set text(size:10pt)
  set table(align:center+top)
  show table:set par(first-line-indent:0pt,leading:2pt)
  set math.equation(numbering:"(1)")
  show math.equation:set block(above:11pt,below:11pt)
  show footnote.entry:set text(font:font,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,justify:true,leading:2pt)
  let sec(t,k,num:false)=if has(s(k)){heading(level:1,numbering:if num{"1.1."}else{none},t);s(k)}
  block(width:100%,inset:(left:10mm),below:18pt,align(center,par(justify: false, first-line-indent: 0pt, text(size:18pt,weight:"bold",upper(meta.title)))))
  if au.len()>0{
    let orgs=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
    block(width:100%,inset:(left:10mm),below:14pt,align(center,text(size:14pt,weight:"bold",{
      for (i,a) in au.enumerate(){
        if i>0{[    ]}
        a.name
        if has(a.at("affiliation",default:"")){
          let k=orgs.position(v=>v==a.affiliation)
          let l=label("affiliation-"+str(k))
          if au.slice(0,i).any(v=>v.at("affiliation",default:"")==a.affiliation){footnote(l)}
          else{[ #footnote(a.affiliation)#l]}
        }
      }
    })))
  }
  if has(s("abstract")){
    block(width:100%,inset:(left:20mm,right:10mm),below:10pt,{
      set text(size:10pt,style:"italic")
      set par(first-line-indent:0pt,leading:2pt,justify:true)
      [#text(size:12pt,weight:"bold",[Abstract:]) #s("abstract")]
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,inset:(left:20mm,right:10mm),below:20pt,{
      set text(size:10pt,style:"italic")
      set par(first-line-indent:0pt,justify:true)
      [#text(size:12pt,weight:"bold",[Key words:]) #meta.keywords_list.join(", ")]
    })
  }
  sec([Introduction],"introduction",num:true)
  s("body")
  sec([Conclusions],"conclusion",num:true)
  sec([Abbreviations],"abbreviations")
  if named{sec([Acknowledgements],"acknowledgements")}
  sec([References],"bibliography")
  if has(s("appendix")){
    counter(heading).update(0)
    let ap(..ns)=[Appendix #numbering("A.1",..ns.pos())]
    set heading(numbering:ap)
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:i=>[(#app-num(i))])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    s("appendix")
  }
}
