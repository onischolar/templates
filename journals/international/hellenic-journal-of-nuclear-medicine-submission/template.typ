#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let authors=meta.authors
  set document(title:meta.title,author:if meta.is_blind{()}else{authors.map(a=>a.name)})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:8.7pt,spacing:13pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:5pt)
  show heading:set block(sticky:true,above:15pt,below:8pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set align(left)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:4pt)
  show figure.caption:set block(width:100%,above:6pt,below:6pt,sticky:true)
  set table(align:left+top)
  show table:set par(justify:false,first-line-indent:0pt,leading:4pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(justify:false,first-line-indent:0pt,leading:3pt)
  set math.equation(numbering:"(1)")
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[Appendix #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let field(title,body)=if has(body){heading(level:1,numbering:none,title);body}
  align(left,text(weight:"bold",meta.title))
  if not meta.is_blind and authors.len()>0{
    parbreak()
    authors.map(a=>a.name).join(", ")
    if has(p("degrees")){parbreak();[*Degrees:* #p("degrees")]}
    parbreak()
    for aff in authors.map(a=>a.at("affiliation",default:"")).filter(has).dedup(){
      aff
      parbreak()
    }
    for a in authors.filter(a=>a.at("corresponding",default:false)){
      [Corresponding author: #a.name]
      if has(a.at("email",default:"")){[ — #a.email]}
      parbreak()
    }
    if has(p("postal")){p("postal");parbreak()}
  }
  if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join(", ")]}
  if has(s("abstract")) or has(s("body")) or has(s("introduction")){pagebreak(weak:true)}
  field("Abstract",s("abstract"))
  field("Introduction",s("introduction"))
  s("body")
  field("Conclusion",s("conclusion"))
  if not meta.is_blind{
    field("Acknowledgements",s("acknowledgements"))
    field("Funding",s("funding"))
    field("Conflict of interest",s("conflict-of-interest"))
  }
  field("Bibliography",s("bibliography"))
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
    s("appendix")
  }
  field("Tables",s("tables"))
  field("Figures",s("figures"))
  field("Figure legends",s("figure-legends"))
}
