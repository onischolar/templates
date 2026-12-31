#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let au=meta.authors
  let mode=meta.at("export_part",default:"manuscript")
  let art=meta.at("article_type",default:"research")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:(amount:1cm,all:true),leading:1.8pt,spacing:1.8pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:1.8pt)
  show heading:set block(sticky:true,above:13.8pt,below:4pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Tab.])
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:1.8pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:1.8pt)
  show footnote:f=>[ (#f.body)]
  set footnote.entry(separator:[])
  show footnote.entry:none
  set math.equation(numbering:"(1)")
  let app-heading(..ns)=if ns.pos().len()==1{[Appendix #ns.pos().first().]}else{numbering("1.1",..ns.pos())}
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==app-heading{
      link(it.target,[Appendix #numbering("1.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let field(name,body)=if has(body){heading(level:1,numbering:none,name);body}
  let authors()=if not meta.is_blind and au.len()>0{
    set par(first-line-indent:0pt)
    align(center,au.map(a=>a.name).join(", "))
    for a in au.map(a=>a.at("affiliation",default:"")).filter(has).dedup(){align(center,a);parbreak()}
    for a in au.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))){[*Corresponding author:* #a.email];parbreak()}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:app-heading)
    let app(n)=[#counter(heading).get().first().#n]
    show figure.where(kind:image):set figure(numbering:app)
    show figure.where(kind:table):set figure(numbering:app)
    set math.equation(numbering:n=>[(#app(n))])
    show heading.where(level:1,numbering:app-heading):it=>{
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
        let nr=if f.numbering==none{none}else{numbering(f.numbering,n)}
        pdf.artifact([#metadata((kind:f.kind,body:if q==none{f.body}else{q.body},title:if q==none{if f.caption==none{none}else{f.caption.body}}else{q.title},translated:if q==none{none}else{q.translated},note:if q==none{none}else{q.note},label:nr))<abc-items>])
        if f.kind==image{block(above:4pt,below:4pt,[Fig. #nr — see the figure at the end.])}
        else{block(above:4pt,below:4pt,[Tab. #nr — see the table at the end.])}
      }else{f}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,label:none))<abc-items>#block(above:4pt,below:4pt)[Unnumbered table — see the table at the end.]])
    body
  }
  align(center,strong(meta.title))
  authors()
  if mode=="cover-letter"{
    heading(level:1,numbering:none,"Cover letter")
    s("cover-letter")
    if not meta.is_blind{field("Funding",s("funding"))}
    field("Statement on the Use of Artificial Intelligence",s("ai-declaration"))
  }else if mode=="supplement"{
    heading(level:1,numbering:none,"Online supplementary material")
    show figure.where(kind:image):set figure(numbering:"S1",supplement:[On-line Suppl. Fig.])
    show figure.where(kind:table):set figure(numbering:"S1",supplement:[On-line Suppl. Tab.])
    s("supplementary")
  }else{
    if has(meta.at("running_title",default:"")){parbreak();[*Running title:* #meta.at("running_title",default:"")]}
    if has(s("body")){parbreak();if art=="short"{[Short communication]}else{[Research paper]}}
    field("Abstract",s("abstract"))
    if meta.keywords_list.len()>0{parbreak();[*Key words:* #meta.keywords_list.sorted().join(", ")]}
    capture({field("Introduction",s("introduction"));s("body");field("Conclusions",s("conclusion"))})
    if not meta.is_blind{
      field("Acknowledgements",s("acknowledgements"))
      field("Funding",s("funding"))
      field("Author contribution statement",s("author-contributions"))
    }
    field("Conflict of interest",s("conflict-of-interest"))
    field("Ethics approval",s("ethics-statement"))
    field("Statement on the Use of Artificial Intelligence",s("ai-declaration"))
    if has(s("bibliography")){
      heading(level:1,numbering:none,"References")
      set par(first-line-indent:0pt,hanging-indent:1cm)
      s("bibliography")
    }
    capture({appendix();s("tables");s("figures")})
    if has(s("supplementary")){parbreak();[Online supplementary material is included in the Online supplement export.]}
    context{
      let items=query(<abc-items>).map(m=>m.value)
      if items.len()>0 or has(s("figure-legends")){
        pagebreak(weak:true)
        heading(level:1,numbering:none,"Table and figure legends")
        for a in items{
          if a.label!=none or a.title!=none{block(width:100%,above:4pt,below:4pt,[#if a.kind==image{[Fig.]}else{[Tab.]} #a.label. #if a.title!=none{a.title}])}
          if a.translated!=none{a.translated}
          if a.note!=none{a.note}
        }
        s("figure-legends")
      }
      for a in items.filter(x=>x.kind==table){
        pagebreak(weak:true)
        let cap=if a.label==none{none}else{[Tab. #a.label. #if a.title!=none{a.title}]}
        show figure.where(kind:table):set block(breakable:true)
        figure(a.body,kind:table,caption:cap,numbering:none,supplement:[],outlined:false)
      }
      for a in items.filter(x=>x.kind==image){
        pagebreak(weak:true)
        align(center,a.body)
        if a.label!=none{align(center,[Fig. #a.label])}
      }
    }
  }
}
