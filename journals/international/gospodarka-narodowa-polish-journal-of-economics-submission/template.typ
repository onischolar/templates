#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let pl=meta.lang_code=="pl"
  let named=not meta.is_blind
  let au=if named {meta.authors} else {()}
  let abs-pl=if pl{(s("abstract"),s("abstract-pl")).filter(has).join([ ])}else{s("abstract-pl")}
  let abs-en=if pl{s("abstract-en")}else{(s("abstract"),s("abstract-en")).filter(has).join([ ])}
  let kw-pl=if pl{meta.keywords_list.join(", ")}else{meta.at("translated_keywords",default:"")}
  let kw-en=if pl{meta.at("translated_keywords",default:"")}else{meta.keywords_list.join(", ")}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:if pl {"pl"}else{"en"},top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8.7pt,spacing:8.7pt,first-line-indent:5mm)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:16pt,below:8.7pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set block(width:100%,sticky:true,above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:if pl {[Rysunek]}else{[Figure]})
  show figure.where(kind:table):set figure(supplement:if pl {[Tabela]}else{[Table]})
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let sec(en,pol,k)=if has(s(k)){
    heading(level:1,if pl{pol}else{en})
    s(k)
  }
  block(width:100%,below:12pt,{
    set par(justify:false,first-line-indent:0pt)
    text(size:12pt,weight:"bold",meta.title)
    if has(meta.at("translated_title",default:"")){parbreak();text(style:"italic",meta.translated_title)}
    for a in au{
      parbreak()
      a.name
      if has(a.at("affiliation",default:"")){[, #a.affiliation]}
      if has(a.at("email",default:"")){[, #a.email]}
    }
  })
  let abstract(a,k,al,kl)={
    if has(a){heading(numbering:none,al);a}
    if has(k){block(width:100%,[#strong(kl): #k])}
  }
  if pl{
    abstract(abs-pl,kw-pl,"Streszczenie","Słowa kluczowe")
    abstract(abs-en,kw-en,"Abstract","Keywords")
  }else{
    abstract(abs-en,kw-en,"Abstract","Keywords")
    abstract(abs-pl,kw-pl,"Streszczenie","Słowa kluczowe")
  }
  if has(meta.at("jel",default:"")){block(width:100%,[#strong[ JEL:] #meta.jel])}
  sec("Introduction","Wprowadzenie","introduction")
  s("body")
  sec("Conclusions","Wnioski","conclusion")
  if named{sec("Acknowledgements","Podziękowania","acknowledgements");sec("Funding","Finansowanie","funding")}
  sec("Declaration of AI use","Oświadczenie dotyczące wykorzystania AI","ai-declaration")
  sec("References","Bibliografia","bibliography")
  if has(s("appendix")){
    counter(heading).update(0)
    let ap(..ns)=[#(if pl {"Załącznik"}else{"Appendix"}) #numbering("A.1",..ns.pos())]
    set heading(numbering:ap)
    let n(i)=[#numbering("A",counter(heading).get().first())#i]
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:i=>[(#n(i))])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    s("appendix")
  }
}
