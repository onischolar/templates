#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let au=meta.authors
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(width:176mm,height:250mm,margin:(left:29.5mm,right:29.5mm,top:30.5mm,bottom:30.5mm),header:context{
    set text(size:8pt)
    if counter(page).get().first()==1{[Acta Polytechnica Hungarica]}
    else{
      grid(columns:(1fr,1fr),gutter:4mm,align:(left,right),if meta.is_blind or au.len()==0{[]}else{[ #au.first().name #if au.len()>1{[et al.]}]},meta.title)
    }
    v(2pt)
    line(length:100%,stroke:0.4pt)
  })
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(justify:true,leading:2pt,spacing:8pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:2pt)
  show heading:set block(sticky:true,above:36pt,below:6pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:2):set block(sticky:true,above:18pt,below:6pt)
  show heading.where(level:3):set text(size:10pt)
  show heading.where(level:3):set block(sticky:true,above:12pt,below:6pt)
  show heading.where(level:4):set text(size:10pt,style:"italic")
  show heading.where(numbering:none):set text(size:10pt)
  show heading.where(numbering:none):set block(above:12pt,below:6pt)
  show figure.caption:it=>block(width:100%,sticky:true,above:6pt,below:6pt,align(center,{
    set text(size:8pt)
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    if it.numbering!=none{[#it.supplement #context it.counter.display(it.numbering)];linebreak()}
    it.body
  }))
  set table(align:center+horizon,stroke:0.4pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[Appendix #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  let field(t,b,numbered:false)=if has(b){heading(level:1,numbering:if numbered{"1.1"}else{none},t);b}
  let appendices()=if has(s("appendix")){
    heading(level:1,numbering:none,"Appendices")
    counter(heading).update(0)
    set heading(numbering:"A.1")
    let app(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:app)
    show figure.where(kind:table):set figure(numbering:app)
    set math.equation(numbering:n=>[(#app(n))])
    show heading.where(level:1,numbering:"A.1"):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
  block(width:100%,below:0pt,text(size:16pt,weight:"bold",meta.title))
  if not meta.is_blind{
    for a in au{
      block(width:100%,above:30pt,below:0pt,text(size:12pt,weight:"bold",a.name))
      let af=a.at("affiliation",default:"")
      let em=a.at("email",default:"")
      if has(af){block(width:100%,below:0pt,af)}
      if has(em){block(width:100%,below:0pt,em)}
    }
  }
  if has(s("abstract")) or meta.keywords_list.len()>0{
    v(36pt)
    line(length:100%,stroke:0.4pt)
    if has(s("abstract")){block(width:100%,above:3pt,text(size:9pt,style:"italic",[Abstract: #s("abstract")]))}
    if meta.keywords_list.len()>0{block(width:100%,above:12pt,text(size:9pt,style:"italic",[Keywords: #meta.keywords_list.join("; ")]))}
    line(length:100%,stroke:0.4pt)
  }
  field("Introduction",s("introduction"),numbered:true)
  s("body")
  field("Conclusions",s("conclusion"))
  if not meta.is_blind{field("Acknowledgement",s("acknowledgements")+s("funding"))}
  field("Conflicts of interest",s("conflict-of-interest"))
  field("References",s("bibliography"))
  appendices()
}
