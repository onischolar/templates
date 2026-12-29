#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named {meta.authors} else {()}
  let mode=meta.at("export_part",default:"manuscript")
  let review=mode=="review"
  let sup=mode=="supplement"
  let leading=if review{15.6pt}else{4pt}
  let san=("Open Sans",)+latin-sans
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(left:18mm,right:18mm,top:25mm,bottom:24mm),columns:if review or sup{1}else{2},numbering:"1",number-align:right+bottom)
  set columns(gutter:7mm)
  set text(font:("Times New Roman",)+latin-serif,size:if review{12pt}else{10pt},lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:leading,spacing:leading,first-line-indent:4mm)
  set heading(numbering:(..ns)=>if ns.pos().len()<=3{numbering("1.1",..ns.pos())}else{none})
  show heading:set text(size:if review{12pt}else{10pt},weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:leading+6pt,below:leading)
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set block(above:0pt)
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set block(above:0pt)
  show heading.where(level:6):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure.caption(separator:[ ])
  show figure.caption:set text(size:if review{12pt}else{8pt})
  show figure.caption:set par(first-line-indent:0pt,leading:if review{15.6pt}else{2pt},justify:false)
  show figure.caption:set align(center)
  show figure.caption:set block(width:100%,sticky:true,above:4pt,below:4pt)
  set table(align:left+top)
  show table:set text(size:if review{12pt}else{8pt})
  show table:set par(first-line-indent:0pt,leading:if review{15.6pt}else{2pt},justify:false)
  show footnote.entry:set text(size:if review{12pt}else{8pt})
  show footnote.entry:set par(first-line-indent:0pt,leading:if review{15.6pt}else{2pt})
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
  let section(title,key,num:false)=if has(s(key)){
    heading(level:1,numbering:if num {"1.1"}else{none},title)
    s(key)
  }
  let front()={
    set text(font:if review{("Times New Roman",)+latin-serif}else{san},size:if review{12pt}else{8pt})
    set par(first-line-indent:0pt,justify:false,leading:if review{15.6pt}else{6pt},spacing:if review{15.6pt}else{6pt})
    text(size:16pt,weight:"bold",meta.title)
    if au.len()>0{
      parbreak()
      text(size:11pt,{
        for (i,a) in au.enumerate(){
          if i>0 {[, ]}
          a.name
          if has(a.at("affiliation",default:"")) {super(str(i+1))}
          if a.at("corresponding",default:false){super([\*])}
        }
      })
      for (i,a) in au.enumerate(){
        if has(a.at("affiliation",default:"")) {parbreak();[#super(str(i+1)) #a.affiliation]}
        if a.at("corresponding",default:false) and has(a.at("email",default:"")){parbreak();[\* Corresponding author, e-mail: #a.email]}
      }
    }
    if has(s("abstract")){parbreak();strong([Abstract]);parbreak();s("abstract")}
    if meta.keywords_list.len()>0{parbreak();strong([Keywords]);parbreak();meta.keywords_list.join(", ")}
    v(12pt)
  }
  if sup{
    text(font:san,size:16pt,weight:"bold",[Supplementary material: #meta.title])
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplementary")
  }else{
    if review{front()}else{place(top,scope:"parent",float:true,front())}
    section([Introduction],"introduction",num:true)
    s("body")
    section([Conclusion],"conclusion",num:true)
    if named{section([Acknowledgement],"acknowledgements")}
    section([Nomenclature],"abbreviations")
    if has(s("bibliography")){
      heading(numbering:none,[References])
      {
        set text(size:if review{12pt}else{8pt})
        set par(first-line-indent:0pt,leading:if review{15.6pt}else{2pt},spacing:if review{15.6pt}else{2pt},justify:false)
        s("bibliography")
      }
    }
    section([Archival sources],"archival-sources")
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
    if has(s("supplementary")){block(width:100%,above:8pt,[Supplementary material is published separately. Choose Export part → Supplement to export it.])}
  }
}
