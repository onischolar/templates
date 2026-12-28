#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let au=meta.authors
  let mode=meta.at("export_part",default:"manuscript")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:if mode=="manuscript"{(left:25mm,right:25mm,top:25mm,bottom:25mm)}else{(left:37.5mm,right:37.5mm,top:47mm,bottom:47mm)},numbering:"1",number-align:center+bottom)
  let fs=if mode=="manuscript"{12pt}else{11pt}
  set text(font:("Times New Roman",)+latin-serif,size:fs,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:4mm,all:true),leading:fs*.15,spacing:fs*.25)
  set heading(numbering:none)
  show heading:set text(size:fs,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:4pt)
  show heading:set block(sticky:true,above:8pt,below:4pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt)
  show figure.caption:set align(center)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,justify:false,leading:2pt)
  show table:set text(size:fs - 1pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  set footnote.entry(separator:[]) if mode=="captions"
  show footnote.entry:e=>context{if not (mode in ("tables","captions")) or not query(<bas-source-note>).any(m=>m.value==e.note.location()){e}}
  set math.equation(numbering:"(1)")
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[Appendix #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let field(t,b)=if has(b){heading(level:1,numbering:none,t);b}
  let titlepart()={
    align(center,text(size:14pt,weight:"bold",upper(meta.title)))
    if not meta.is_blind and au.len()>0{
      let af=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
      align(center,text(weight:"bold",{
        for (i,a) in au.enumerate(){
          if i>0{[, ]}
          a.name
          let a1=a.at("affiliation",default:"")
          if has(a1){super(str(af.position(v=>v==a1)+1))}
          if a.at("corresponding",default:false){super([\*])}
        }
      }))
    }
    if has(s("abstract")){
      v(6pt)
      align(center,strong("Abstract"))
      s("abstract")
    }
    if meta.keywords_list.len()>0{parbreak();[*Key words:* #meta.keywords_list.join(", ")]}
    if has(p("msc")){parbreak();[*Mathematics Subject Classification (2020):* #p("msc")]}
  }
  let addresses()=if not meta.is_blind and (au.len()>0 or has(p("author_ids")) or has(p("postal_addresses"))){
    let af=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
    v(12pt)
    for (i,a) in af.enumerate(){
      align(left,[#super(str(i+1)) #a])
    }
    for a in au.filter(a=>has(a.at("email",default:""))){
      align(left,[#a.name — #a.email])
    }
    if has(p("postal_addresses")){parbreak();p("postal_addresses")}
    if has(p("author_ids")){parbreak();[*ORCID / Scopus:* #p("author_ids")]}
  }
  let appendix()=if has(s("appendix")){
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
  let body()={
    field("Introduction",s("introduction"))
    s("body")
    field("Conclusions",s("conclusion"))
  }
  let capture(content,only:false)={
    show figure:f=>context{
      if f.kind in (image,table){
        let q=oni-parts(f)
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        let label=if f.numbering==none{none}else{numbering(f.numbering,n)}
        pdf.artifact([#metadata((kind:f.kind,body:if q==none{f.body}else{q.body},title:if q==none{if f.caption==none{none}else{f.caption.body}}else{q.title},translated:if q==none{none}else{q.translated},note:if q==none{none}else{q.note},label:label,supplement:f.supplement))<bas-parts>])
        if not only{
          if f.kind==image{block(above:4pt,below:4pt,[Fig. #label — see the Captions export and submit the original image separately.])}
          else{block(above:4pt,below:4pt,[Table #label — see the Tables export.])}
        }
      }else if not only{f}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,label:none,supplement:[Table]))<bas-parts>#if not only{block(above:4pt,below:4pt)[Unnumbered table — see the Tables export.]}])
    if only{
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<bas-source-note>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact(content)
    }else{content}
  }
  if mode in ("tables","captions"){
    strong(meta.title)
    parbreak()
    capture({body();appendix();s("tables");s("figures")},only:true)
    context{
      let items=query(<bas-parts>).map(m=>m.value)
      if mode=="tables"{
        for (i,a) in items.filter(x=>x.kind==table).enumerate(){
          if i>0{pagebreak(weak:true)}
          let cap=if a.label!=none{[Table #a.label. #if a.title!=none{a.title}]}
          if cap!=none{
            show figure.where(kind:table):set block(breakable:true)
            figure(a.body,kind:table,caption:cap,numbering:none,supplement:[],outlined:false)
          }else{
            show figure.where(kind:table):set block(breakable:measure(a.body,width:135mm).height>185mm)
            figure(a.body,kind:table,caption:none,numbering:none,outlined:false)
          }
          if a.translated!=none{block(a.translated)}
          if a.note!=none{block(a.note)}
        }
      }else{
        heading(level:1,numbering:none,"Figure and table captions")
        for a in items{
          if a.label!=none or a.title!=none{
            block(width:100%,above:4pt,below:4pt,[#a.supplement #a.label. #if a.title!=none{a.title}])
          }
          if a.translated!=none{block(a.translated)}
          if a.note!=none{block(a.note)}
        }
        s("figure-legends")
      }
    }
  }else{
    titlepart()
    if mode=="production"{capture(body())}else{body()}
    if not meta.is_blind{
      field("Acknowledgements",s("acknowledgements"))
      field("Funding",s("funding"))
      field("Conflict of interest",s("conflict-of-interest"))
    }
    field("References",s("bibliography"))
    if mode=="production"{
      capture({appendix();s("tables");s("figures")})
      if has(s("figure-legends")){parbreak();[Figure legends are in the Captions export.]}
    }else{
      appendix()
      s("tables")
      s("figures")
      field("Figure legends",s("figure-legends"))
    }
    addresses()
  }
}
