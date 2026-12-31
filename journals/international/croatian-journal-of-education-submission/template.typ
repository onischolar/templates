#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let hr=meta.at("export_part",default:"manuscript")=="translation"
  let T(en,hr-text)=if hr{hr-text}else{en}
  let au=meta.authors
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:center+bottom)
  set text(font:("Calibri",)+latin-sans,size:11pt,lang:if hr{"hr"}else{"en"},top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:1cm,all:true),leading:1.65pt,spacing:1.65pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:1.8pt)
  show heading:set block(sticky:true,above:12.65pt,below:1.65pt)
  show figure.where(kind:image):set figure(supplement:[#T("Figure","Slika")])
  show figure.where(kind:table):set figure(supplement:[#T("Table","Tablica")])
  show figure.caption:it=>block(width:100%,sticky:true,above:4pt,below:4pt,align(center,{
    set text(size:10pt)
    set par(justify:false,first-line-indent:0pt,leading:2pt)
    if it.numbering!=none{[#it.supplement #context it.counter.display(it.numbering)];linebreak()}
    emph(it.body)
  }))
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:1.5pt)
  set table(align:left+top)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt)
  set math.equation(numbering:"(1)")
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[#T("Appendix","Prilog") #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let field(name,body)=if has(body){heading(level:1,numbering:none,name);body}
  let capture(body)={
    show figure:f=>context{
      if f.kind in (image,table){
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        let nr=if f.numbering==none{[] }else{numbering(f.numbering,n)}
        pdf.artifact(block(width:100%,above:4pt,below:4pt,[#f.supplement #nr — prikazuje se u cjelovitom rukopisu na engleskom jeziku.]))
      }else{f}
    }
    show table:t=>pdf.artifact(block(width:100%,above:4pt,below:4pt,[Tablica bez broja — prikazuje se u cjelovitom rukopisu na engleskom jeziku.]))
    body
  }
  let appendix()=if has(s("appendix")){
    heading(level:1,numbering:none,T("Appendices","Prilozi"))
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
  align(center,text(size:14pt,weight:"bold",meta.title))
  if not meta.is_blind and au.len()>0{
    set par(first-line-indent:0pt)
    align(center,au.map(a=>a.name).join(", "))
    for af in au.map(a=>a.at("affiliation",default:"")).filter(has).dedup(){align(center,af);parbreak()}
  }
  if has(s("abstract")){heading(level:1,numbering:none,T("Abstract","Sažetak"));emph(s("abstract"))}
  if meta.keywords_list.len()>0{
    parbreak()
    set par(first-line-indent:0pt)
    [*#T("Keywords","Ključne riječi"):* #meta.keywords_list.sorted().join("; ")]
  }
  let main()={
    field(T("Introduction","Uvod"),s("introduction"))
    s("body")
    field(T("Conclusion","Zaključak"),s("conclusion"))
  }
  if hr{capture(main())}else{main()}
  if (not meta.is_blind and (has(s("acknowledgements")) or has(s("funding")))) or has(s("conflict-of-interest")){
    heading(level:1,numbering:none,T("Acknowledgements","Zahvale"))
    if not meta.is_blind{s("acknowledgements");s("funding")}
    s("conflict-of-interest")
  }
  field(T("Ethical approval","Etičko odobrenje"),s("ethics-statement"))
  field(T("AI use","Uporaba umjetne inteligencije"),s("ai-declaration"))
  if has(s("bibliography")){
    if hr{parbreak();[Popis literature prikazuje se u cjelovitom rukopisu na engleskom jeziku.]}
    else{
      heading(level:1,numbering:none,"References")
      set par(first-line-indent:0pt,hanging-indent:1cm)
      s("bibliography")
    }
  }
  if hr{capture(appendix())}else{appendix()}
}
