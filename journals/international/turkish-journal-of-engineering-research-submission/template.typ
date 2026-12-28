#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let pv(k)=if named{g(k)}else{""}
  let c(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,y:15mm),numbering:"1",header:none,footer:context align(right,str(counter(page).get().first())))
  set text(font:("Cambria",)+latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:(amount:5mm,all:true),leading:1.5pt,spacing:4pt,justify:true)
  block(width:100%,below:8pt,{
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
    grid(columns:(30mm,1fr,30mm),align:center+horizon,
      image("journal-emblem.png",width:25mm,alt:"Turkish Journal of Engineering emblem"),
      align(center,{text(size:18pt,top-edge:18pt,weight:"bold",[Turkish Journal of Engineering]);parbreak();link("https://dergipark.org.tr/en/pub/tuje",[https://dergipark.org.tr/en/pub/tuje]);parbreak();[e-ISSN: 2587-1366];if has(pv("publication_info")){parbreak();pv("publication_info")}}),
      image("journal-cover.jpeg",width:21mm,alt:"Turkish Journal of Engineering cover"))
    line(length:100%,stroke:.5pt)
  })
  block(width:100%,below:5pt,text(size:9pt,top-edge:9pt,if g("article_type",d:"research")=="review"{[Review Article:]}else{[Research Article:]}))
  block(width:100%,sticky:true,below:7pt,{set par(first-line-indent:0pt,justify:false);text(size:14pt,top-edge:14pt,weight:"bold",meta.title)})
  if authors.len()>0{
    block(width:100%,below:5pt,{
      set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
      authors.enumerate().map(((i,a))=>[#strong(a.name)#super(str(i+1))#if a.at("corresponding",default:false){super([\*])}]).join(", ")
      parbreak()
      for (i,a) in authors.enumerate(){
        if units(a).len()>0 or has(a.at("email",default:"")){[#super(str(i+1)) #units(a).join("; ") #if has(a.at("email",default:"")){[e-mail: #a.email]}];parbreak()}
        let orcid=a.at("orcid",default:"")
        if has(orcid){[ORCID: #if orcid.starts-with("http"){link(orcid,orcid)}else{link("https://orcid.org/"+orcid,"https://orcid.org/"+orcid)}];parbreak()}
      }
      let email=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).join("; ")
      if has(email) or has(pv("corresponding_phone")){[\* Correspondence: #email #if has(pv("corresponding_phone")){[; Tel.: #pv("corresponding_phone")]}]}
    })
  }
  let abstract=c(s("abstract"),s("abstract-en"))
  let keywords=meta.keywords_list.join(", ")
  if has(abstract) or has(keywords){
    block(width:100%,above:7pt,below:7pt,{
      set par(first-line-indent:0pt,leading:1.5pt,spacing:3pt,justify:true)
      line(length:100%,stroke:.5pt)
      grid(columns:(41mm,1fr),column-gutter:4mm,align:left+top,
        {
          set par(justify:false)
          if has(pv("received")) or has(pv("revised")) or has(pv("accepted")){
            strong[Article History:];parbreak()
            for (k,l) in (("received",[Received:]),("revised",[Revised:]),("accepted",[Accepted:])){if has(pv(k)){[#l #pv(k)];parbreak()}}
          }
          if has(keywords){strong[Keywords:];parbreak();keywords}
          if has(pv("article_doi")){parbreak();[DOI: #pv("article_doi")]}
        },
        {if has(abstract){strong[Abstract];parbreak();abstract}})
      line(length:100%,stroke:.5pt)
    })
  }
  let sub(t,x,required:false)=if has(x) or required{block(width:100%,sticky:true,above:7pt,below:3pt,strong(t));set par(first-line-indent:0pt);if has(x){x}else{[Not provided.]};parbreak()}
  sub([Contribution to the field statement:],s("contribution"),required:has(s("body")))
  sub([Highlights:],s("highlights"),required:has(s("body")))
  sub([Nomenclature],s("symbols"));sub([Abbreviations],s("abbreviations"))
  set heading(numbering:"1.1.")
  show heading:it=>context block(width:100%,sticky:true,above:8pt,below:4pt,{
    set par(first-line-indent:0pt,justify:false)
    strong([#if it.numbering!=none{counter(heading).display(it.numbering);[ ]}#if it.level==1{upper(it.body)}else{it.body}])
  })
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.caption:set text(size:10pt,top-edge:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(center,[#strong([#it.supplement #it.counter.display(it.numbering)#if it.kind==table{[:]}else{[.]}]) #it.body]))
  set table(align:left+top,inset:4pt,stroke:none)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt,top-edge:8pt)
  s("body");s("figures");s("tables")
  let statement(t,x,required:false)=if has(x) or required{
    block(width:100%,sticky:true,above:8pt,below:3pt,strong(t))
    set par(first-line-indent:0pt)
    if has(x){x}else{[Not provided.]}
    parbreak()
  }
  let full=has(s("body"))
  statement([Acknowledgements],if named{s("acknowledgements")}else{if has(s("acknowledgements")){[Withheld for anonymous review.]}},required:full)
  statement([Funding],if named{s("funding")}else{g("blind_funding_statement")},required:full)
  statement([Conflicts of Interest],if named{s("conflicts-of-interest")}else{g("blind_conflict_statement")},required:full)
  statement([Data Availability Statement],if named{s("data-availability")}else{g("blind_data_statement")},required:full)
  statement([Institutional Review Board Statement],if named{s("ethics")}else{g("blind_ethics_statement")},required:full)
  statement([CRediT Author Statement],if named{s("author-contributions")}else{g("blind_contribution_statement")},required:full)
  statement([Informed Consent and Consent for Publication],if named{s("consent")}else{g("blind_consent_statement")})
  statement([Permissions and Copyright],if named{s("permissions")}else{g("blind_permissions_statement")})
  statement([Generative AI Declaration],if named{s("ai-disclosure")}else{g("blind_ai_statement")})
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:3pt,hanging-indent:14pt)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):it=>context block(width:100%,sticky:true,above:8pt,below:4pt,strong([Appendix #counter(heading).display("A"). #it.body]))
    set figure(numbering:"1")
    s("appendix")
  }
}
