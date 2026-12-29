#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let decl-empty(k)={
    if k=="ethics" {
      if meta.at("ethics_status",default:"unspecified")=="not-required"{[Ethical approval was not required for this study.]} else{[Not applicable]}
    }else if k in ("conflicts","conflict-of-interest","competing-interests"){
      if meta.at("conflict_status",default:"unspecified")=="none"{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]} else{[Not applicable]}
    }else if k=="funding"{
      if meta.at("funding_status",default:"unspecified")=="none"{[The author(s) received no financial support for the research, authorship, and/or publication of this article.]} else{[Not applicable]}
    }else{[Not applicable]}
  }

  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","cover", "manuscript")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false)
    let rt=""
    grid(columns:(1fr,auto),column-gutter:12pt,if has(rt) and counter(page).get().first()>1{text(rt)}else{[]},str(counter(page).get().first()))
  },footer:none)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:7pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>strong([#it.body. ])
  show heading.where(level:5):it=>strong(emph([#it.body. ]))
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:4pt)
  show table:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  let notice(body)=block(width:100%,above:10pt,below:10pt,text(size:10pt,style:"italic",body))
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let keys()=if meta.keywords_list.len()>0{block(width:100%,above:12pt,below:12pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  let author-block()=if named{
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block(units.join("; "))}
      for (label,v) in (("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(v){block([#label: #v])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
  }
  let declarations()=if named{
    sect("Author note","author-note")
    sect("Acknowledgments","acknowledgements")
    sect("Author contributions","author-contributions")
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")) {
      let value=if available(k){s(k)} else{decl-empty(k)}
      if value not in (none,[],[ ],""){heading(level:2,numbering:none,label);value;parbreak()}
    }
    sect("Permissions","permissions")
    sect("AI use disclosure","ai-declaration")
  }
  let titlepage()={
    title()
    author-block()
    
    declarations()
  }
  let abs()={
    if available("abstract") or has(g("trial_registration")){
      heading(numbering:none)[Abstract]
      if available("abstract"){s("abstract")}
      if has(g("trial_registration")){block([#strong[Trial registration:] #g("trial_registration")])}
    }
    keys()
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let flow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
  let appendix(export:false)=if available("appendix"){
    let body=s("appendix")
    let pieces=if body.has("children"){body.children}else{(body,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        show heading.where(level:1):h=>if not export{
          block(width:100%,above:24pt,below:15.6pt,sticky:true,align(center,strong([Appendix#if cuts.len()>1{[ #letter]}#if has(h.body) and h.body!=[Appendix]{linebreak();h.body}])))
        }
        if cuts.len()==0 and not export{heading(level:1,[Appendix])}
        flow(pieces.slice(start,stop).join())
      }
    }
  }
  let translation()={
    let lang=g("translated_language",d:"auto")
    if lang in ("ja","ko","zh-TW"){oni-passage(lang,s("translated-abstract"))}
    else if lang=="auto"{s("translated-abstract")}
    else{
      set text(lang:lang)
      s("translated-abstract")
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="cover"{if named{title();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");if available("supplement"){refs()}}
  else if mode in ("open-anonymous","open-named"){
    set page(header:none,footer:none)
    let key=if mode=="open-anonymous"{"open-research-anonymous"}else{"open-research-named"}
    if available(key) and (mode=="open-anonymous" or not meta.is_blind){
      set text(font:("Times New Roman",)+latin-serif,size:12pt)
      set par(leading:3pt,spacing:8pt,first-line-indent:0pt)
      [As part of IARR's encouragement of open research practices, the author(s) have provided the following information:]
      parbreak()
      s(key)
    }else{title()}
  }
  else if mode=="translation"{
    title()
    if available("translated-abstract"){
      heading(numbering:none)[Abstract]
      translation()
      block(above:12pt,[When multiple-language abstracts are provided, the authors confirm — under their own responsibility — that the translation of the abstract into their mother-tongue language corresponds to the English version and that the translation of the abstract is factually correct and linguistically accurate.])
    }
  }
  else{
    if named{titlepage();pagebreak(weak:true)}
    title()
    abs()
    flow(s("body"))
    s("tables")
    s("figures")
    refs()
    if available("appendix"){pagebreak(weak:true);appendix()}
    if mode=="complete"{
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if available("translated-abstract"){pagebreak(weak:true);heading(numbering:none)[Translated abstract];translation();block(above:12pt,[When multiple-language abstracts are provided, the authors confirm — under their own responsibility — that the translation of the abstract into their mother-tongue language corresponds to the English version and that the translation of the abstract is factually correct and linguistically accurate.])}
      if available("open-research-anonymous"){pagebreak(weak:true);sect("Anonymous Open Research Statement","open-research-anonymous")}
      if named and available("open-research-named"){pagebreak(weak:true);sect("Named Open Research Statement","open-research-named")}
      if named and available("cover-letter"){pagebreak(weak:true);sect("Cover letter","cover-letter")}
    }else{
      if available("supplement"){notice([Supplementary material is not included here.])}
      if available("translated-abstract"){notice([The translated abstract belongs to the accepted manuscript files.])}
      if available("open-research-anonymous"){notice([The anonymized open research statement is a separate submission file.])}
    }
  }
}
