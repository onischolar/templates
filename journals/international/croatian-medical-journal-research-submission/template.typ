#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let mode=meta.at("export_part",default:"manuscript")
  let authors=meta.authors
  set document(title:meta.title,author:if meta.is_blind{()}else{authors.map(a=>a.name)})
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:15.6pt,spacing:21.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:5pt)
  show heading:set block(sticky:true,above:20pt,below:10pt)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:4pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,sticky:true,above:6pt,below:6pt)
  set table(align:left+top)
  show table:set par(justify:false,first-line-indent:0pt,leading:3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(justify:false,first-line-indent:0pt,leading:3pt)
  set math.equation(numbering:"(1)")
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[Appendix #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let field(title,body)=if has(body){heading(level:1,numbering:none,title);body}
  let titleblock()={
    set par(justify:false,first-line-indent:0pt,leading:8pt,spacing:8pt)
    if has(p("article_type")){p("article_type");parbreak()}
    text(size:14pt,weight:"bold",meta.title)
    if not meta.is_blind and authors.len()>0{
      parbreak()
      let affs=authors.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
      for (i,a) in authors.enumerate(){
        if i>0{[, ]}
        a.name
        let aff=a.at("affiliation",default:"")
        if has(aff){super(str(affs.position(x=>x==aff)+1))}
      }
      parbreak()
      for (i,aff) in affs.enumerate(){[#super(str(i+1)) #aff];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        [Corresponding author: #a.name]
        if has(a.at("email",default:"")){[ — #a.email]}
        parbreak()
      }
    }
  }
  let abst()={
    if ("abstract","abstract-background","abstract-methods","abstract-results","abstract-conclusion").any(k=>has(s(k))) or has(p("trial_registration")){
      heading(level:1,numbering:none,"Abstract")
      s("abstract")
      for (key,label) in (("abstract-background","Aims"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusion","Conclusion")){
        if has(s(key)){parbreak();[*#label.* #s(key)]}
      }
      if has(p("trial_registration")){parbreak();[*Trial registration:* #p("trial_registration")]}
      if has(p("evidence_level")){parbreak();[*Level of evidence or relevance:* #p("evidence_level")]}
    }
    if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join(", ")]}
  }
  let declarations()={
    if not meta.is_blind{
      field("Acknowledgments",s("acknowledgements"))
      field("Funding",s("funding"))
      field("Declaration of authorship",s("author-contributions"))
      field("Competing interests",s("conflict-of-interest"))
    }
  }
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
  let capture(body)={
    show figure:f=>context{
      if f.kind in (image,table){
        let q=oni-parts(f)
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        let label=if f.numbering==none{none}else{numbering(f.numbering,n)}
        pdf.artifact([#metadata((kind:f.kind,body:if q==none{f.body}else{q.body},title:if q==none{if f.caption==none{none}else{f.caption.body}}else{q.title},translated:if q==none{none}else{q.translated},note:if q==none{none}else{q.note},label:label,supplement:f.supplement))<cmj-parts>])
        if f.kind==image{
          block(width:100%,above:6pt,below:6pt,[Figure #label — legend at the end of the manuscript; supply the original figure separately.])
        }else{
          block(width:100%,above:6pt,below:6pt,[Table #label — see the table at the end of the manuscript.])
        }
      }else{f}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,label:none,supplement:[Table]))<cmj-parts>#block(above:6pt,below:6pt)[Unnumbered table — see the table at the end of the manuscript.]])
    body
  }
  if mode=="title-page"{
    titleblock()
  }else if mode=="acknowledgements"{
    titleblock()
    declarations()
  }else{
    titleblock()
    if has(s("abstract")) or ("abstract-background","abstract-methods","abstract-results","abstract-conclusion").any(k=>has(s(k))){parbreak()}
    abst()
    capture({
      let meth(h)=h.level==1 and h.body in ([Methods],[Materials and Methods],[Materials and methods],[Patients and Methods],[Patients/Material and Methods],[Patients and methods])
      show heading.where(level:1):h=>context{
        h
        let candidates=query(heading.where(level:1)).filter(meth)
        if has(s("ethics-approval")) and meth(h) and candidates.len()>0 and candidates.first().location()==h.location(){
          block(width:100%,above:5pt,below:5pt,[*Ethical approval.* #s("ethics-approval")])
        }
      }
      field("Introduction",s("introduction"))
      s("body")
      field("Conclusion",s("conclusion"))
      context if has(s("ethics-approval")) and not query(heading.where(level:1)).any(meth){
        field("Ethical approval",s("ethics-approval"))
      }
      appendices()
      s("tables")
      s("figures")
    })
    if mode=="complete"{declarations()}
    else if not meta.is_blind and ("acknowledgements","funding","author-contributions","conflict-of-interest").any(k=>has(s(k))){
      parbreak()
      [Acknowledgments and author disclosures are in the separate Acknowledgments export.]
    }
    if has(s("bibliography")){field("References",{set par(justify:false,first-line-indent:0pt);s("bibliography")})}
    context{
      let rows=query(<cmj-parts>).map(m=>m.value)
      for a in rows.filter(x=>x.kind==table){
        pagebreak(weak:true)
        counter(footnote).update(0)
        let marks=("*","†","‡","§","‖","¶")
        set footnote(numbering:n=>marks.at(calc.rem(n - 1,marks.len()))*(calc.quo(n - 1,marks.len())+1))
        let cap=if a.label!=none{[Table #a.label. #if a.title!=none{a.title}]}
        if cap!=none{
          show figure.where(kind:table):set block(breakable:true)
          figure(a.body,kind:table,caption:cap,numbering:none,outlined:false,supplement:[])
        }else{
          show figure.where(kind:table):set block(breakable:measure(a.body,width:159mm).height>235mm)
          figure(a.body,kind:table,caption:none,numbering:none,outlined:false)
        }
        if a.translated!=none{block(a.translated)}
        if a.note!=none{block(a.note)}
      }
      let images=rows.filter(x=>x.kind==image)
      if images.len()>0 or has(s("figure-legends")){
        pagebreak(weak:true)
        heading(level:1,numbering:none,"Figure legends")
        for a in images{
          block(width:100%,above:6pt,below:6pt,[Figure #a.label. #if a.title!=none{a.title}])
          if a.translated!=none{block(a.translated)}
          if a.note!=none{block(a.note)}
          if mode=="complete"{align(center,a.body)}
        }
        s("figure-legends")
      }
    }
  }
}
