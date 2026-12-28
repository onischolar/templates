#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let mode=meta.at("export_part",default:"manuscript")
  let authors=meta.authors
  set document(title:meta.title,author:if meta.is_blind{()}else{authors.map(a=>a.name)})
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:5mm,all:true),leading:1.65pt,spacing:6pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:6pt)
  show heading:set par(justify:false,first-line-indent:0pt,leading:2pt)
  show heading.where(level:1,numbering:none):it=>{block(above:12pt,below:6pt,sticky:true,upper(it.body))}
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:2pt)
  set table(align:left+top)
  show table:set par(justify:false,first-line-indent:0pt,leading:2pt)
  set footnote.entry(separator:[]) if mode=="figure-captions"
  show footnote.entry:set text(size:11pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(justify:false,first-line-indent:0pt,leading:14.3pt,spacing:14.3pt)
  show footnote.entry:entry=>context{if not (mode in ("tables","figure-captions")) or not query(<bcc-source-footnote>).any(m=>m.value==entry.note.location()){entry}}
  set math.equation(numbering:"(1)",supplement:[Eqns.])
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[Appendix #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let field(title,body)=if has(body){heading(level:1,numbering:none,title);body}
  let appendices()={
    if has(s("appendix")){
      heading(level:1,numbering:none,"APPENDICES")
      counter(heading).update(0)
      set heading(numbering:"A.1")
      show heading.where(level:1,numbering:"A.1"):it=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }
      let app(n)=[#numbering("A",counter(heading).get().first()).#n]
      show figure.where(kind:image):set figure(numbering:app)
      show figure.where(kind:table):set figure(numbering:app)
      set math.equation(numbering:n=>[(#app(n))])
      s("appendix")
    }
  }
  let body()={
    field("INTRODUCTION",s("introduction"))
    s("body")
    field("CONCLUSIONS",s("conclusion"))
    if not meta.is_blind{field("ACKNOWLEDGEMENTS",s("acknowledgements"))}
    field("CONFLICT OF INTEREST",s("conflict-of-interest"))
    appendices()
    s("tables")
    s("figures")
    if mode=="main-text" and has(s("figure-legends")){[Figure legends are in the Figure captions export.]}else{s("figure-legends")}
  }
  let affs=authors.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
  let names()={
    let given=p("author_byline").split(";").filter(has)
    for (i,a) in authors.enumerate(){
      if i>0{[, ]}
      if i < given.len(){given.at(i)}
      else{
        let parts=a.name.split(" ").filter(has)
        if parts.len()==2 and not parts.first().ends-with("."){
          [#parts.first().at(0). #parts.last()]
        }else{a.name}
      }
      let aff=a.at("affiliation",default:"")
      if affs.len()>1 and has(aff){super(str(affs.position(x=>x==aff)+1))}
      if a.at("corresponding",default:false){super([\*])}
    }
  }
  let titleblock()={
    set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:6pt)
    align(center,text(size:12pt,weight:"bold",meta.title))
    if not meta.is_blind and authors.len()>0{
      align(center,strong(names()))
      for (i,aff) in affs.enumerate(){align(center,[#if affs.len()>1{super(str(i+1))} #aff]);parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))){
        align(left,text(size:10pt,[\* Correspondence: #a.email]))
      }
    }
    if has(s("abstract")){field("ABSTRACT",s("abstract"))}
    if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join(", ")]}
  }
  let capture(content,only:false)={
    show figure: f=>context{
      if f.kind in (image,table){
        let q=oni-parts(f)
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        pdf.artifact([#metadata((kind:f.kind,body:if q==none{f.body}else{q.body},title:if q==none{if f.caption==none{none}else{f.caption.body}}else{q.title},translated:if q==none{none}else{q.translated},note:if q==none{none}else{q.note},n:n,label:if f.numbering==none{none}else{numbering(f.numbering,n)},supplement:f.supplement))<bcc-items>])
        if not only{
          if f.kind==table{[Table #numbering(f.numbering,n) — see the Tables export.]}
          else{[Fig. #numbering(f.numbering,n) — see the Figure captions export; supply the original image separately.]}
        }
      }else if not only{f}
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,n:none,label:none,supplement:[Table]))<bcc-items>#if not only{block(above:6pt,below:6pt)[Unnumbered table — see the Tables export.]}])
    }
    if only{
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<bcc-source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact(content)
    }else{content}
  }
  let refs()=if has(s("bibliography")){
    pagebreak(weak:true)
    field("REFERENCES",{
      set par(justify:false,first-line-indent:0pt)
      s("bibliography")
    })
  }
  if mode=="references"{
    if has(meta.title){strong(meta.title);parbreak()}
    field("REFERENCES",{
      set par(justify:false,first-line-indent:0pt)
      s("bibliography")
    })
  }else if mode in ("tables","figure-captions"){
    if has(meta.title){strong(meta.title);parbreak()}
    heading(level:1,numbering:none,if mode=="tables"{"TABLES"}else{"FIGURE CAPTIONS"})
    capture(body(),only:true)
    context{
      let kind=if mode=="tables"{table}else{image}
      for (i,item) in query(<bcc-items>).map(m=>m.value).filter(i=>i.kind==kind).enumerate(){
        let cap=if item.n!=none{[#item.supplement #item.label. #if item.title!=none{item.title}]}
        if kind==table{
          if i>0{pagebreak(weak:true)}
          if cap!=none{
            show figure.where(kind:table):set block(breakable:true)
            figure(item.body,kind:table,caption:cap,numbering:none,outlined:false,supplement:[])
          }else{
            show figure.where(kind:table):set block(breakable:measure(item.body,width:170mm).height>245mm)
            figure(item.body,kind:table,caption:none,numbering:none,outlined:false)
          }
          if item.translated!=none{block(item.translated)}
          if item.note!=none{block(item.note)}
        }else{
          if cap!=none{block(width:100%,sticky:true,above:6pt,below:6pt,cap)}
          if item.translated!=none{block(item.translated)}
          if item.note!=none{block(item.note)}
        }
        parbreak()
      }
    }
    if mode=="figure-captions"{s("figure-legends")}
  }else{
    titleblock()
    if mode=="main-text"{
      capture(body())
      if has(s("bibliography")){parbreak();[References are in the References export.]}
    }else{
      body()
      refs()
    }
  }
}
