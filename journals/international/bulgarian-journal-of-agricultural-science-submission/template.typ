#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let au=meta.authors
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:8.7pt,spacing:14pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:4pt)
  show heading:set block(sticky:true,above:16pt,below:8pt)
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set align(left)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:4pt)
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
  let field(t,b)=if has(b){heading(level:1,numbering:none,t);b}
  align(left,text(size:14pt,weight:"bold",meta.title))
  if not meta.is_blind and au.len()>0{
    parbreak()
    let af=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
    for (i,a) in au.enumerate(){
      if i>0{[, ]}
      a.name
      let x=a.at("affiliation",default:"")
      if has(x){super(str(af.position(v=>v==x)+1))}
      if a.at("corresponding",default:false){super([\*])}
    }
    parbreak()
    for (i,x) in af.enumerate(){[#super(str(i+1)) #x];parbreak()}
    for a in au.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))){
      [\* Corresponding author: #a.email]
      parbreak()
    }
    if has(meta.at("orcid_list",default:"")){[*ORCID:* #meta.orcid_list];parbreak()}
  }
  field("Abstract",s("abstract"))
  if meta.keywords_list.len()>0{parbreak();[*Key words:* #meta.keywords_list.join(", ")]}
  let capture(body)={
    show figure.where(kind:table):f=>context{
      let q=oni-parts(f)
      let n=counter(figure.where(kind:table)).at(f.location()).first()
      let label=if f.numbering==none{none}else{numbering(f.numbering,n)}
      pdf.artifact([#metadata((body:if q==none{f.body}else{q.body},title:if q==none{if f.caption==none{none}else{f.caption.body}}else{q.title},translated:if q==none{none}else{q.translated},note:if q==none{none}else{q.note},label:label))<bjas-tables>])
      block(above:6pt,below:6pt,[Table #label — see the table at the end.])
    }
    show table:t=>pdf.artifact([#metadata((body:t,title:none,translated:none,note:none,label:none))<bjas-tables>#block(above:6pt,below:6pt)[Unnumbered table — see the table at the end.]])
    body
  }
  capture({field("Introduction",s("introduction"));s("body");field("Conclusions",s("conclusion"))})
  if not meta.is_blind{
    field("Acknowledgements",s("acknowledgements"))
    field("Funding",s("funding"))
    field("Conflict of interest",s("conflict-of-interest"))
    field("AI use disclosure",s("ai-declaration"))
  }
  let entries=slots.at("bib_entries",default:()).sorted(key:e=>e.at("order",default:e.index))
  let manual=slots.at("bib_manual",default:none)
  if entries.len()>0 or has(manual){
    heading(level:1,numbering:none,"References")
    if has(manual){manual}
    let language=(bg:"Bg",ru:"Ru",sr:"Sr",zh:"Ch",en:"En")
    let localized=entries.map(e=>{
      let code=e.at("lang",default:"en")
      let tail=if code=="en" or not has(code){[.]}else{[ (#language.at(code,default:upper(code.at(0))+code.slice(1))).]}
      e+ (body:e.body+tail)
    })
    if localized.len()>0{oni-bib-default(mode:"hanging",entries:localized)}
  }
  if has(s("appendix")){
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
    capture(s("appendix"))
  }
  capture(s("tables"))
  s("figures")
  context{
    for a in query(<bjas-tables>).map(m=>m.value){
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
  }
}
