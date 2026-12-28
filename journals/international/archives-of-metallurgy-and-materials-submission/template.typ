#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let mode=meta.at("export_part",default:"manuscript")
  let authors=meta.authors
  let font=("Times New Roman",)+latin-serif
  set document(title:meta.title,author:if meta.is_blind{()}else{authors.map(a=>a.name)})
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:center+bottom)
  set text(font:font,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:true,first-line-indent:(amount:5mm,all:true))
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(leading:5pt,first-line-indent:0pt,justify:false)
  show heading:set block(above:18pt,below:12pt,sticky:true)
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[TABLE])
  show figure.caption:set block(width:100%,sticky:true,above:6pt,below:6pt)
  show figure.caption:set par(leading:5pt,first-line-indent:0pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top)
  show table:set par(leading:3pt,first-line-indent:0pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:4pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Eq.])
  let appendix-eq(n)=[(#numbering("A",counter(heading).get().first()).#n)]
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==math.equation and e.numbering!=none{let n=counter(math.equation).at(e.location()).first()
      let q=if e.numbering==appendix-eq{[(#numbering("A",counter(heading).at(e.location()).first()).#n)]}else{numbering(e.numbering,n)}
      link(it.target,[Eq. #q])}
    else if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[Appendix #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let field(title,body,numbered:false)=if has(body){heading(level:1,numbering:if numbered{"1.1."}else{none},title);body}
  let appendices()=if has(s("appendix")){
    field("Appendices",{
      counter(heading).update(0)
      set heading(numbering:"A.1")
      let app(n)=[#numbering("A",counter(heading).get().first()).#n]
      show figure.where(kind:image):set figure(numbering:app)
      show figure.where(kind:table):set figure(numbering:app)
      set math.equation(numbering:appendix-eq)
      show heading.where(level:1,numbering:"A.1"):it=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }
      s("appendix")
    })
  }
  let capture(body)={
    show figure:f=>context{
      if f.kind in (image,table){
        let q=oni-parts(f)
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        let label=if f.numbering==none{none}else{numbering(f.numbering,n)}
        pdf.artifact([#metadata((kind:f.kind,body:if q==none{f.body}else{q.body},title:if q==none{if f.caption==none{none}else{f.caption.body}}else{q.title},translated:if q==none{none}else{q.translated},note:if q==none{none}else{q.note},label:label,supplement:f.supplement))<amm-parts>])
        block(width:100%,above:6pt,below:6pt,align(center,[< #f.supplement #label >]))
      }else{f}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,label:none,supplement:[TABLE]))<amm-parts>#block(above:6pt,below:6pt,align(center,[< Unnumbered table >]))])
    body
  }
  let captions()=context{
    let rows=query(<amm-parts>).map(m=>m.value).filter(i=>i.kind==image)
    if rows.len()>0 or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(level:1,numbering:none,"Figure captions")
      for a in rows{
        block(width:100%,above:6pt,below:6pt,[#a.supplement #a.label. #if a.title!=none{a.title}])
        if a.translated!=none{block(a.translated)}
        if a.note!=none{block(a.note)}
        if mode=="complete"{align(center,a.body)}
      }
      s("figure-legends")
    }
  }
  let tables()=context{
    let rows=query(<amm-parts>).map(m=>m.value).filter(i=>i.kind==table)
    for (i,a) in rows.enumerate(){
      pagebreak(weak:true)
      let cap=if a.label!=none{[#a.supplement #a.label. #if a.title!=none{a.title}]}
      if cap!=none{
        show figure.where(kind:table):set block(breakable:true)
        figure(a.body,kind:table,caption:cap,numbering:none,outlined:false,supplement:[])
      }else{
        show figure.where(kind:table):set block(breakable:measure(a.body,width:150mm).height>230mm)
        figure(a.body,kind:table,caption:none,numbering:none,outlined:false)
      }
      if a.translated!=none{block(a.translated)}
      if a.note!=none{block(a.note)}
    }
  }
  {
    set par(justify:false,first-line-indent:0pt,leading:6pt)
    if not meta.is_blind and authors.len()>0{
      let affs=authors.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
      align(center,strong({
        for (i,a) in authors.enumerate(){
          if i>0{[, ]}
          a.name
          let aff=a.at("affiliation",default:"")
          if has(aff){super("*"*(affs.position(x=>x==aff)+1))}
        }
      }))
      for (i,aff) in affs.enumerate(){align(center,[#super("*"*(i+1)) #aff])}
      parbreak()
    }
    align(center,strong(meta.title))
    field("Abstract",s("abstract"))
    if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join(", ")]}
  }
  if ("introduction","body","conclusion","bibliography","appendix","figures","tables").any(k=>has(s(k))){pagebreak(weak:true)}
  capture({
    field("Introduction",s("introduction"),numbered:true)
    s("body")
    field("Conclusion",s("conclusion"),numbered:true)
    if not meta.is_blind{field("Acknowledgement",s("acknowledgements"))}
    appendices()
    s("figures")
    s("tables")
  })
  if has(s("bibliography")){
    pagebreak(weak:true)
    field("References",{set par(justify:false,first-line-indent:0pt);s("bibliography")})
  }
  if not meta.is_blind{
    for a in authors.filter(a=>a.at("corresponding",default:false)){
      heading(level:1,numbering:none,"Correspondence address")
      set par(justify:false,first-line-indent:0pt)
      [#p("contact_title") #a.name]
      if has(p("postal")){parbreak();p("postal")}
      if has(p("phone")){parbreak();[Telephone: #p("phone")]}
      if has(a.at("email",default:"")){parbreak();[E-mail: #a.email]}
    }
  }
  captions()
  tables()
}
