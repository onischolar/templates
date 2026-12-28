#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let mode=meta.at("export_part",default:"manuscript")
  let au=meta.authors
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:8.7pt,spacing:14pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:16pt,below:8pt)
  show heading:set par(first-line-indent:0pt,leading:4pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,sticky:true,above:6pt,below:6pt)
  set table(align:left+top)
  show table:set par(justify:false,first-line-indent:0pt,leading:3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  show footnote.entry:e=>context{if mode!="tables" or not query(<pj-source-note>).any(m=>m.value==e.note.location()){e}}
  set math.equation(numbering:"(1)")
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[Appendix #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let field(t,b)=if has(b){heading(level:1,numbering:none,t);b}
  let title()={
    text(size:14pt,weight:"bold",meta.title)
    if has(p("running_title")){parbreak();[*Running title:* #p("running_title")]}
    if not meta.is_blind and au.len()>0{
      parbreak()
      let af=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
      let corr=au.position(a=>a.at("corresponding",default:false))
      if corr==none{corr=0}
      for (i,a) in au.enumerate(){
        if i>0{[, ]}
        a.name
        let x=a.at("affiliation",default:"")
        if af.len()>1 and has(x){super(str(af.position(v=>v==x)+1))}
        if i==corr{
          if has(p("postal")) or has(a.at("email",default:"")){
            footnote(numbering:"*",[Corresponding author: #a.name. #if has(p("postal")){p("postal")} #if has(a.at("email",default:"")){a.email}])
          }else{super([\*])}
        }
      }
      parbreak()
      for (i,x) in af.enumerate(){
        if af.len()>1{super(str(i+1))}
        x
        parbreak()
      }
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
  let capture(body,only:false)={
    show figure:f=>context{
      if f.kind in (image,table){
        let q=oni-parts(f)
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        let label=if f.numbering==none{none}else{numbering(f.numbering,n)}
        pdf.artifact([#metadata((kind:f.kind,body:if q==none{f.body}else{q.body},title:if q==none{if f.caption==none{none}else{f.caption.body}}else{q.title},translated:if q==none{none}else{q.translated},note:if q==none{none}else{q.note},label:label))<pj-items>])
        if not only{
          if f.kind==image{block(above:6pt,below:6pt,[Figure #label — see legend at the end; submit the original figure separately.])}
          else{block(above:6pt,below:6pt,[Table #label — #if mode=="complete"{[see the table at the end.]}else{[see the separate Tables export.]}])}
        }
      }else if not only{f}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,label:none))<pj-items>#if not only{block(above:6pt,below:6pt)[Unnumbered table — see the Tables export or Complete manuscript.]}])
    if only{
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<pj-source-note>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact(body)
    }else{body}
  }
  let main()={
    field("Introduction",s("introduction"))
    s("body")
    field("Conclusions",s("conclusion"))
  }
  if mode=="tables"{
    strong(meta.title)
    parbreak()
    capture({main();appendices();s("tables");s("figures")},only:true)
  }else{
    title()
    if meta.keywords_list.len()>0{parbreak();[*Key words:* #meta.keywords_list.join(", ")]}
    field("Abstract",s("abstract"))
    field("List of acronyms",s("abbreviations"))
    capture(main())
    if not meta.is_blind{
      field("Acknowledgements",s("acknowledgements"))
      field("Research funding",s("funding"))
      field("Conflict of interests",s("conflict-of-interest"))
      field("Generative AI declaration",s("ai-declaration"))
    }
    field("References",s("bibliography"))
    capture({appendices();s("tables");s("figures")})
  }
  context{
    let parts=query(<pj-items>).map(m=>m.value)
    if mode in ("tables","complete"){
      for (i,a) in parts.filter(x=>x.kind==table).enumerate(){
        if i>0 or mode=="complete"{pagebreak(weak:true)}
        let cap=if a.label!=none{[Table #a.label. #if a.title!=none{a.title}]}
        if cap!=none{
          show figure.where(kind:table):set block(breakable:true)
          figure(a.body,kind:table,caption:cap,numbering:none,supplement:[],outlined:false)
        }else{
          show figure.where(kind:table):set block(breakable:measure(a.body,width:160mm).height>235mm)
          figure(a.body,kind:table,caption:none,numbering:none,outlined:false)
        }
        if a.translated!=none{block(a.translated)}
        if a.note!=none{block(a.note)}
      }
    }
    if mode!="tables"{
      let images=parts.filter(x=>x.kind==image)
      if images.len()>0 or has(s("figure-legends")){
        pagebreak(weak:true)
        heading(level:1,numbering:none,"Legends to figures")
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
