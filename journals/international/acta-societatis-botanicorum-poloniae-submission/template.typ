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
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:15.6pt,spacing:21pt)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document") if meta.at("line_numbers",default:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:5pt)
  show heading:set block(sticky:true,above:24pt,below:12pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:4pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,sticky:true,above:6pt,below:6pt)
  show figure:set par.line(numbering:none)
  set table(align:left+top)
  show table:set par(justify:false,first-line-indent:0pt,leading:3pt)
  show table:set par.line(numbering:none)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  set math.equation(numbering:"(1)")
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[Appendix #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let field(t,b)=if has(b){heading(level:1,numbering:none,t);b}
  if has(p("article_type")){p("article_type");parbreak()}
  text(size:14pt,weight:"bold",meta.title)
  if not meta.is_blind and au.len()>0{
    parbreak()
    let af=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
    for (i,a) in au.enumerate(){
      if i>0{[, ]}
      a.name
      let x=a.at("affiliation",default:"")
      if af.len()>1 and has(x){super(str(af.position(v=>v==x)+1))}
    }
    parbreak()
    for (i,x) in af.enumerate(){
      if af.len()>1{super(str(i+1))}
      x
      parbreak()
    }
    for a in au.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))){[*Correspondence:* #a.email];parbreak()}
  }
  field("Abstract",s("abstract"))
  if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join("; ")]}
  if has(p("running_title")){parbreak();[*Running head:* #p("running_title")]}
  if has(s("introduction")) or has(s("body")) or has(s("conclusion")){pagebreak(weak:true)}
  let capture(body)={
    show figure:f=>context{
      if f.kind in (image,table){
        let q=oni-parts(f)
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        let label=if f.numbering==none{none}else{numbering(f.numbering,n)}
        pdf.artifact([#metadata((kind:f.kind,body:if q==none{f.body}else{q.body},title:if q==none{if f.caption==none{none}else{f.caption.body}}else{q.title},translated:if q==none{none}else{q.translated},note:if q==none{none}else{q.note},label:label))<asbp-items>])
        if f.kind==image{block(above:6pt,below:6pt,[Figure #label — see the caption at the end; submit the original figure separately.])}
        else{block(above:6pt,below:6pt,[Table #label — see the table at the end.])}
      }else{f}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,label:none))<asbp-items>#block(above:6pt,below:6pt)[Unnumbered table — see the table at the end.]])
    body
  }
  capture({field("Introduction",s("introduction"));s("body");field("Conclusions",s("conclusion"))})
  if not meta.is_blind{
    field("Acknowledgements",s("acknowledgements"))
    field("Financing",s("funding"))
    field("Authors’ contributions",s("author-contributions"))
    field("Conflict of interest",s("conflict-of-interest"))
  }
  field("References",s("bibliography"))
  capture({s("tables");s("figures")})
  context{
    let items=query(<asbp-items>).map(m=>m.value)
    for a in items.filter(x=>x.kind==table){
      pagebreak(weak:true)
      let cap=if a.label!=none{[Table #a.label. #if a.title!=none{a.title}]}
      if cap!=none{
        show figure.where(kind:table):set block(breakable:true)
        figure(a.body,kind:table,caption:cap,numbering:none,outlined:false,supplement:[])
      }else{
        show figure.where(kind:table):set block(breakable:measure(a.body,width:160mm).height>235mm)
        figure(a.body,kind:table,caption:none,numbering:none,outlined:false)
      }
      if a.translated!=none{block(a.translated)}
      if a.note!=none{block(a.note)}
    }
    let images=items.filter(x=>x.kind==image)
    if images.len()>0 or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(level:1,numbering:none,"Figure captions")
      for a in images{
        block(width:100%,above:6pt,below:6pt,[Figure #a.label. #if a.title!=none{a.title}])
        if a.translated!=none{block(a.translated)}
        if a.note!=none{block(a.note)}
        if mode=="complete"{align(center,a.body)}
      }
      s("figure-legends")
    }
  }
  if has(s("appendix")) or has(s("supplementary")){
    pagebreak(weak:true)
    heading(level:1,numbering:none,"Supporting information")
    counter(heading).update(0)
    set heading(numbering:"A.1")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("appendix")
    s("supplementary")
  }
}
