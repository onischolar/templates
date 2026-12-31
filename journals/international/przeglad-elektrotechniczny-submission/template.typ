#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let pl=meta.lang_code=="pl"
  let blind=meta.is_blind
  let san=("Arial",)+latin-sans
  let abs-pl=if pl {(s("abstract"),s("abstract-pl")).filter(has).join([ ])} else {s("abstract-pl")}
  let abs-en=if pl {s("abstract-en")} else {(s("abstract"),s("abstract-en")).filter(has).join([ ])}
  let kw-pl=if pl {meta.keywords_list.join(", ")} else {meta.at("translated_keywords",default:"")}
  let kw-en=if not pl {meta.keywords_list.join(", ")} else {meta.at("translated_keywords",default:"")}
  set document(title:meta.title,author:if blind {()} else {meta.authors.map(a=>a.name)})
  set page(paper:"a4",margin:(top:18mm,left:18mm,right:18mm,bottom:25mm),columns:2)
  set columns(gutter:5mm)
  set text(font:san,size:9pt,lang:if pl {"pl"} else {"en"},top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.8pt,spacing:1.8pt,first-line-indent:5mm)
  set heading(numbering:none)
  show heading:set text(size:9pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:2pt)
  show figure.where(kind:image):set figure(supplement:if pl {[Rys.]} else {[Fig.]})
  show figure.where(kind:table):set figure(supplement:if pl {[Tabela]} else {[Table]})
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,sticky:true,above:4pt,below:4pt)
  show table:set text(size:8pt)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  set math.equation(numbering:"(1)",number-align:left, supplement:if pl {[Równanie]} else {[Eq.]})
  show math.equation:set text(size:10pt)
  show math.equation:set block(above:6pt,below:6pt)
  let sec(t,b)={
    if has(b) {heading(level:1,t);b}
  }
  let front()={
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:4pt)
    if not blind and meta.authors.len()>0 {
      align(right,text(size:10pt,{
        for (i,a) in meta.authors.enumerate(){
          if i>0 {[, ]}
          [#a.name#super(str(i+1))]
        }
      }))
      let orc=meta.authors.enumerate().filter(x=>has(x.last().at("orcid",default:"")))
      if orc.len()>0 {
        align(right,text(size:8pt,[ORCID: #orc.map(x=>[#(x.first()+1). #x.last().orcid]).join("; ")]))
      }
    }
    v(8pt)
    align(center,text(size:16pt,weight:"bold",meta.title))
    let alt-title=meta.at("translated_title",default:"")
    if has(alt-title) {align(right,text(size:10pt,style:"italic",alt-title))}
    v(8pt)
    set text(size:7.5pt,style:"italic")
    set par(justify:true,first-line-indent:0pt,leading:1.7pt,spacing:4pt)
    for (a,k,al,kl) in (if pl {((abs-pl,kw-pl,"Streszczenie","Słowa kluczowe"),(abs-en,kw-en,"Abstract","Keywords"))} else {((abs-en,kw-en,"Abstract","Keywords"),(abs-pl,kw-pl,"Streszczenie","Słowa kluczowe"))}) {
      if has(a) {block(width:100%,[#strong(al): #a])}
      if has(k) {block(width:100%,[#strong(kl): #k])}
    }
    v(8pt)
  }
  place(top,scope:"parent",float:true,front())
  sec(if pl {"Wstęp"} else {"Introduction"},s("introduction"))
  s("body")
  sec(if pl {"Wnioski"} else {"Conclusions"},s("conclusion"))
  if not blind {
    for k in ("acknowledgements","funding","competing-interests") {
      if has(s(k)) {
        block(width:100%,text(style:"italic",s(k)))
      }
    }
    if meta.authors.len()>0 or has(s("author-biographies")) {
      block(width:100%,{
        set text(size:8pt)
        set par(first-line-indent:0pt)
        strong(if pl {"Autorzy: "} else {"Authors: "})
        for (i,a) in meta.authors.enumerate() {
          if i>0 {[; ]}
          a.name
          if has(a.at("affiliation",default:"")) {[, #a.affiliation]}
          if has(a.at("email",default:"")) {[, e-mail: #a.email]}
        }
        if has(s("author-biographies")) {parbreak();s("author-biographies")}
      })
    }
  }
  if has(s("bibliography")){
    heading(level:1,if pl {"LITERATURA"} else {"REFERENCES"})
    {
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      s("bibliography")
    }
  }
  sec(if pl {"Oświadczenie dotyczące wykorzystania AI"} else {"Declaration of AI use"},s("ai-use"))
  if has(s("appendix")){
    counter(heading).update(0)
    let ap-head(..ns)=[#(if pl {"Załącznik"} else {"Appendix"}) #numbering("A.1",..ns.pos())]
    set heading(numbering:ap-head)
    let appnum(n)=[#numbering("A",counter(heading).get().first())#n]
    show figure.where(kind:image):set figure(numbering:appnum)
    show figure.where(kind:table):set figure(numbering:appnum)
    set math.equation(numbering:n=>[(#appnum(n))])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    s("appendix")
  }
}
