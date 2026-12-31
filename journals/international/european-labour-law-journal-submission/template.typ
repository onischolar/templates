#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=15.6pt
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("I.",..n.pos())}else if n.pos().len()==2{numbering("A.",n.pos().last())}else{numbering("1.",n.pos().last())})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:24pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set text(style:"normal",weight:"regular")
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:4):set text(weight:"bold")
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:3.8pt,spacing:3.8pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:4pt)
  show image.where(alt:none):set image(alt:"Description not supplied.")
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(left,strong(meta.title)))}
  let identity()=if named{
    set par(first-line-indent:0pt)
    for (i,a) in people.enumerate(){
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      let author-position=(a.at("department",default:""),a.at("address",default:""),a.at("note",default:"")).filter(has)
      let author-note={
        if author-position.len()>0{author-position.join("; ")}
        if units.len()>0{if author-position.len()>0{[; ]};units.join("; ")}
        if i==0 and present("author-note"){parbreak();s("author-note")}
      }
      block([#strong(a.name)#if has(author-note){footnote(numbering:"*",author-note)}#if units.len()>0{[, #units.join("; ")]}])
      let contacts=("email","phone","fax","orcid").map(k=>a.at(k,default:"")).filter(has).dedup()
      if contacts.len()>0{block(contacts.join("; "))}
      if has(a.at("present_address",default:"")){block([Present address (#a.name): #a.present_address])}
    }
    if people.len()==0 and present("author-note"){footnote(numbering:"*",s("author-note"))}
    if present("present-address"){section("Additional present address details","present-address")}
    let a=people.find(p=>p.at("corresponding",default:false) and has(p.at("email",default:"")))
    if a==none{a=people.find(p=>has(p.at("email",default:"")))}
    if a!=none{block([Correspondence: #a.name, #a.email#if has(a.at("phone",default:"")){[, #a.phone]}#if has(a.at("address",default:"")){[, #a.address]}])}
  }
  let abstract()={
    if present("abstract"){block(sticky:true,strong[Abstract]);s("abstract");parbreak()}
    if has(g("clinical_registration")){block([Trial registration: #g("clinical_registration")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
  }
  let decls()=if named{
    section("Acknowledgments","acknowledgements")
    section("Author contributions","author-contributions")
    heading(numbering:none)[Statements and Declarations]
    for (label,key) in (("Ethical considerations","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")){
      heading(level:2,numbering:none,label)
      if present(key){s(key)}
      else if key=="conflicts" and g("conflict_status")=="none"{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}
      else if key=="funding" and g("funding_status")=="none"{[The author(s) received no specific funding for this research.]}
      else{[Not applicable]}
      parbreak()
    }
    section("AI disclosure","ai-use")
    section("Permissions","permissions")
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if present("appendix"){context{
    let save-h=counter(heading).get()
    let save-i=counter(figure.where(kind:image)).get()
    let save-t=counter(figure.where(kind:table)).get()
    let save-e=counter(math.equation).get()
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h
    }
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]}
    c;parbreak()
    counter(heading).update(save-h);counter(figure.where(kind:image)).update(save-i);counter(figure.where(kind:table)).update(save-t);counter(math.equation).update(save-e)
  }}
  if mode=="title"{title();identity();decls();return}
  if mode=="cover"{title();if named{identity();section("Cover letter","cover-letter")};return}
  if mode=="supplement"{heading(numbering:none)[Supplementary material];s("supplement");s("supplementary");return}
  title();identity();counter(footnote).update(0);abstract();s("body");s("tables");s("figures");appendix()
  if named{decls()}else{
    for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Data availability","data-availability"),("AI disclosure","ai-use")){section(label,k+"-blind")}
  }
  if present("notes"){block([Additional note#footnote(s("notes"))])}
  refs()
  section("Additional figure captions","figure-legends");section("Additional table notes","table-legends")
  if mode=="complete"{section("Supplementary material","supplement");s("supplementary");if named{section("Cover letter","cover-letter")}}
  else{if present("supplement") or present("supplementary"){block([Supplementary material is supplied separately.])};if named and present("cover-letter"){block([Cover letter is supplied separately.])}}
}
