#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let ua=meta.lang_code=="uk" or meta.lang_code=="uk-UA"
  let word(en,uk)=if ua{uk}else{en}
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:2cm,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1cm,all:true),leading:1.8pt,spacing:1.8pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:7pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:true,align(center,[
    #if it.numbering!=none{[#it.supplement #context it.counter.display(it.numbering). ]}
    #it.body
  ]))
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top,inset:3pt)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  show footnote.entry:set text(size:10pt)
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let codes()={
    set par(first-line-indent:0pt)
    if has(g("udc")){block([#strong[#word("UDC","УДК"):] #g("udc")])}
    if has(g("jel_codes")){block([#strong[JEL:] #g("jel_codes")])}
  }
  let title()=if has(meta.title){
    block(width:100%,above:10pt,below:10pt,sticky:true,align(center,strong(upper(meta.title))))
  }
  let authors()=if named{
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
    for a in people{
      block(width:100%,above:8pt,below:3pt,sticky:true,align(center,strong(a.name)))
      set text(style:"italic")
      let aff=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let details=("credentials","degrees","position","location").map(k=>a.at(k,default:"")).filter(has)+aff
      if details.len()>0{block(details.join(", "))}
      if has(a.at("email",default:"")){block([E-mail: #a.email])}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      if a.at("corresponding",default:false){block(word([Corresponding author],[Автор для листування]))}
    }
  }
  let abstract(k:"abstract",english:false)={
    if present(k){
      set text(size:11pt,style:"italic")
      set par(first-line-indent:(amount:1cm,all:true),leading:1.65pt,spacing:1.65pt,justify:true)
      block(width:100%,above:8pt,below:4pt,sticky:true,strong(if english{[Abstract]}else{word([Abstract],[Анотація])}))
      s(k)
      parbreak()
    }
    let keys=if english and ua{g("keywords_en")}else{meta.keywords_list.join("; ")}
    if has(keys){
      set text(size:11pt,style:"italic")
      block(width:100%,above:4pt,[#strong[#if english{[Keywords]}else{word("Keywords","Ключові слова")}:] #keys])
    }
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    {
      show heading.where(level:1):set align(center)
      heading(numbering:none,word([REFERENCES],[СПИСОК ЛІТЕРАТУРИ]))
    }
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:1cm)}
    else{s("bib_manual")}
  }
  let appendix()=if present("appendix"){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    counter(heading).update(0)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        set heading(numbering:(..n)=>if n.pos().len()==1{[#word("Appendix","Додаток") #letter]}else{none})
        if cuts.len()==0{heading(numbering:none)[#word("Appendix","Додаток") #letter]}
        pieces.slice(start,end).join()
      }
    }
  }
  if mode=="author-details"{
    title()
    authors()
    if named{section(word("Author information","Відомості про авторів"),"author-note")}
  }else if mode=="abstract"{
    title()
    if named{authors()}
    abstract(k:if present("author-abstract"){"author-abstract"}else{"abstract"},english:true)
  }else{
    codes()
    authors()
    title()
    abstract()
    s("body")
    s("figures")
    s("tables")
    appendix()
    section(word("Notes","Примітки"),"notes")
    if named{
      section(word("Acknowledgments","Подяки"),"acknowledgements")
      section(word("Conflict of Interest Statement","Заява про конфлікт інтересів"),"conflicts")
      section(word("Funding Disclosure","Фінансування"),"funding")
      section(word("Data Availability Statement","Доступність даних"),"data-availability")
      section(word("AI declaration","Декларація щодо ШІ"),"ai-declaration")
      if mode=="complete"{section(word("Author information","Відомості про авторів"),"author-note")}
      else if present("author-note"){block([#word("Additional author information is supplied in the separate author-information file.","Додаткові відомості про авторів подаються окремим файлом.")])}
    }
    section(word("Supporting information","Додаткові матеріали"),"supplement")
    refs()
    if present("author-abstract"){
      pagebreak(weak:true)
      abstract(k:"author-abstract",english:true)
    }
  }
}
