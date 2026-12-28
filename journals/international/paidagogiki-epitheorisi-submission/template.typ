#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ])
  let au=meta.authors
  let gr=meta.lang_code=="el"
  let T(en,el)=if gr{el}else{en}
  let F=T("Figure","Σχήμα")
  let TB=T("Table","Πίνακας")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:false,first-line-indent:(amount:1.25cm,all:true),leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:13.8pt,below:8.7pt)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[#F])
  show figure.where(kind:table):set figure(supplement:[#TB])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:8.7pt)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  show figure.caption:set align(left)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:6pt,justify:false)
  set math.equation(numbering:"(1)")
  let field(n,b)=if has(b){heading(level:1,numbering:none,n);b}
  let appword=T("Appendix","Παράρτημα")
  let app-heading(..nums)=if nums.pos().len()==1{[#appword #numbering("A",nums.pos().first()):]}else{numbering("A.1",..nums.pos())}
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==app-heading{
      link(it.target,[#appword #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:app-heading,supplement:[#appword])
    let nr(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    show heading.where(level:1,numbering:app-heading):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
  let bib-section(n)={
    let manual=slots.at("bib_manual",default:none)
    if has(manual) or has(s("bibliography")){
      heading(level:1,numbering:none,n)
      set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
      render-bib(slots.bibliography)
    }
  }
  show figure.caption:set text(weight:"bold")
  show heading.where(level:2):set text(style:"normal")
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  let authors()={
    if not meta.is_blind and au.len()>0{
      set par(first-line-indent:0pt)
      for a in au{
        text(weight:"bold",a.name)
        parbreak()
        if has(a.at("affiliation",default:"")){a.at("affiliation",default:"");parbreak()}
        if has(a.at("email",default:"")){a.at("email",default:"");parbreak()}
      }
      for (label,value) in ((T("Academic title","Ιδιότητα"),g("academic_title")),(T("Postal address","Ταχυδρομική διεύθυνση"),g("postal_address")),(T("Telephone","Τηλέφωνο"),g("telephone")),(T("Fax","Φαξ"),g("fax"))){
        if has(value){[#label: #value];parbreak()}
      }
      s("author-note")
    }
  }
  let part=meta.at("export_part",default:"main")
  align(center,text(weight:"bold",meta.title))
  if part=="author-info"{
    authors()
  }else{
    {
      show strong:it=>emph(it.body)
      show underline:it=>emph(it.body)
      field(T("Introduction","Εισαγωγή"),s("introduction"))
      s("body")
      field(T("Conclusion","Συμπεράσματα"),s("conclusion"))
      if not meta.is_blind{field(T("Acknowledgements","Ευχαριστίες"),s("acknowledgements"))}
      s("tables")
      s("figures")
      s("figure-legends")
      appendix()
    }
    bib-section(T("References","Βιβλιογραφία"))
    if has(s("abstract")){heading(level:1,numbering:none,T("Abstract","Περίληψη"));block(sticky:meta.keywords_list.len()>0,s("abstract"))}
    if meta.keywords_list.len()>0{
      parbreak();[#text(weight:"bold",T("Keywords","Λέξεις-κλειδιά")): #meta.keywords_list.join(", ")]
    }
    if has(s("abstract-other")){heading(level:1,numbering:none,if gr{[Abstract]}else{[Περίληψη]});block(sticky:has(g("keywords_other")),s("abstract-other"))}
    if has(g("keywords_other")){
      parbreak();[#text(weight:"bold",if gr{"Keywords"}else{"Λέξεις-κλειδιά"}): #g("keywords_other")]
    }
    if not meta.is_blind and (au.len()>0 or has(s("author-note"))){
      pagebreak(weak:true)
      heading(level:1,numbering:none,T("Author information","Στοιχεία συγγραφέων"))
      authors()
    }
  }
}
