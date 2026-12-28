#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let names=meta.authors.map(a=>a.name)
  let san=("Open Sans",)+latin-sans
  let serif=("Times New Roman",)+latin-serif
  let mode=meta.at("export_part",default:"manuscript")
  let review=mode=="review"
  set document(title:meta.title,author:if meta.is_blind{()}else{names})
  set page(paper:"a4",margin:(left:20mm,right:15mm,top:25mm,bottom:24mm),columns:if review {1}else{2},numbering:"1",number-align:right+bottom)
  set columns(gutter:6mm)
  set text(font:serif,size:if review{12pt}else{10pt},lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:if review{15.6pt}else{4pt},spacing:if review{15.6pt}else{4pt},first-line-indent:4mm)
  set heading(numbering:"1.1")
  let appendix-eq(n)=[(#numbering("A",counter(heading).get().first())#n)]
  let appendix-heading(..ns)=[Appendix #numbering("A.1",..ns.pos())]
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==appendix-heading{
      link(it.target,[Appendix #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else if e!=none and e.func()==math.equation and e.numbering!=none{
      let n=counter(math.equation).at(e.location()).first()
      let q=if e.numbering==appendix-eq{[(#numbering("A",counter(heading).at(e.location()).first())#n)]}else{numbering(e.numbering,n)}
      link(it.target,[Eq. #q])
    }else{it}
  }
  show heading:set text(size:if review{12pt}else{10pt},weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:if review{15.6pt}else{4pt})
  show heading:set block(sticky:true,above:if review{21.6pt}else{10pt},below:if review{15.6pt}else{4pt})
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set text(style:"italic",weight:"regular")
  show heading.where(level:6):set heading(numbering:none)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure.caption(separator:[ ])
  show figure.caption:set text(size:if review{12pt}else{8pt})
  show figure.caption:set par(justify:false,leading:if review{15.6pt}else{2pt},first-line-indent:0pt)
  show figure.caption:set align(center)
  show figure.caption:set block(width:100%,sticky:true,above:4pt,below:4pt)
  set table(align:left+top)
  show table:set text(size:if review{12pt}else{8pt})
  show table:set par(justify:false,first-line-indent:0pt,leading:if review{15.6pt}else{2pt})
  show footnote.entry:set text(size:if review{12pt}else{8pt})
  show footnote.entry:set par(first-line-indent:0pt,leading:if review{15.6pt}else{2pt})
  set math.equation(numbering:"(1)",supplement:[Eq.])
  let section(title,body,numbered:false) = {
    heading(level:1,numbering:if numbered{"1.1"}else{none},title)
    body
  }
  if mode=="supplement"{
    place(top,scope:"parent",float:true,{
      set text(font:san,size:16pt,weight:"bold")
      set par(justify:false,first-line-indent:0pt,leading:4pt)
      [Supplementary material: #meta.title]
    })
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplementary")
  }else{
    let front()={
      set text(font:if review{serif}else{san},size:if review{12pt}else{8pt})
      set par(justify:false,first-line-indent:0pt,leading:if review{15.6pt}else{6pt},spacing:if review{15.6pt}else{5pt})
      align(left,text(size:16pt,weight:"bold",meta.title))
      if not meta.is_blind and names.len()>0 {
        v(6pt)
        text(size:if review{12pt}else{11pt},{
          for (i,a) in meta.authors.enumerate(){
            if i>0{[, ]}
            a.name
            if has(a.at("affiliation",default:"")){super(str(i+1))}
            if a.at("corresponding",default:false){super([\*])}
          }
        })
        parbreak()
        for (i,a) in meta.authors.enumerate(){
          if has(a.at("affiliation",default:"")){[#(i+1) #a.affiliation];parbreak()}
          if has(a.at("email",default:"")) and a.at("corresponding",default:false){[\* Corresponding author, e-mail: #a.email];parbreak()}
        }
      }
      if has(s("abstract")){v(6pt);strong("Abstract");parbreak();s("abstract")}
      if meta.keywords_list.len()>0{parbreak();strong("Keywords");parbreak();meta.keywords_list.join(", ")}
      v(12pt)
    }
    if review{front()}else{place(top,scope:"parent",float:true,front())}
    if has(s("introduction")){section("Introduction",s("introduction"),numbered:true)}
    s("body")
    if has(s("conclusion")){section("Conclusion",s("conclusion"),numbered:true)}
    if not meta.is_blind and has(s("acknowledgements")){section("Acknowledgement",s("acknowledgements"))}
    if has(s("abbreviations")){section("Nomenclature",s("abbreviations"))}
    if has(s("bibliography")){
      section("References",{
        set text(size:if review{12pt}else{8pt})
        set par(justify:false,first-line-indent:0pt,leading:if review{15.6pt}else{2pt},spacing:if review{15.6pt}else{2pt})
        s("bibliography")
      })
    }
    if has(s("appendix")){
      {
        counter(heading).update(0)
        set heading(numbering:appendix-heading)
        let app-num(n)=[#numbering("A",counter(heading).get().first())#n]
        show figure.where(kind:image):set figure(numbering:app-num)
        show figure.where(kind:table):set figure(numbering:app-num)
        set math.equation(numbering:appendix-eq)
        show heading.where(level:1,numbering:appendix-heading):h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        s("appendix")
      }
    }
    if has(s("supplementary")){
      [Supplementary material is submitted separately. Select Export part → Supplementary material to export it.]
    }
  }
}
