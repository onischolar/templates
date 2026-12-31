#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(gap:7pt,clearance:12pt)
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,strong(meta.title)))}
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
      if units.len()>0{block(units.join("; "))}
      for (label,k) in (("Department","department"),("Location","location"),("Address","address"),("Telephone","phone"),("Email","email"),("ORCID","orcid"),("Present address","present_address"),("Author note","note")){
        let v=a.at(k,default:"")
        if has(v){block([#label: #v])}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    if has(g("short_title")){block([Short title: #g("short_title")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    sect("Contact details","contact-details")
  }
  let front()={
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let private()=if named{
    sect("Author note","author-note")
    sect("Acknowledgments","acknowledgements")
    sect("Funding","funding")
    sect("Competing interests","conflicts")
    sect("Author contributions","author-contributions")
    sect("AI use disclosure","ai-disclosure")
    sect("AI use statement","ai-declaration")
    sect("Author biography","biography")
  }
  let public()={
    sect("Consent",if named{"consent-participate"}else{"consent-blind"})
    sect("Data availability",if named{"data-availability"}else{"data-availability-blind"})
    sect("Data access restrictions",if named{"data-restriction"}else{"data-restriction-blind"})
    if not named{sect("AI use disclosure","ai-declaration-blind");sect("Competing interests","conflicts-blind")}
  }
  let ethics-note()={
    let k=if named{"ethics"}else{"ethics-blind"}
    if available(k){block(width:100%,[Research ethics#footnote(s(k))])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  if mode=="title"{title();ident();front();if named{private();public()}}
  else if mode=="cover"{if named{title();ident();sect("Cover letter","cover-letter");sect("Response to reviewers","response-to-reviewers")}}

  else if mode=="supplement"{title();sect("Supplementary material","supplement");public();refs()}
  else{
    title()
    ident()
    front()
    ethics-note()
    let body=s("body")
    let ai=if named{s("ai-methods")}else{s("ai-methods-blind")}
    if has(body) and has(ai){
      let children=body.at("children",default:(body,))
      let j=children.position(x=>x.func()==heading and lower(number-text(x.body)).contains("method"))
      if j==none{body;block([AI use in methods: #ai])}
      else{children.slice(0,j+1).join();block([AI use in methods: #ai]);children.slice(j+1).join()}
    }else{body}
    s("tables")
    s("figures")
    if available("notes"){block(width:100%,[#strong[Additional explanatory material:] #s("notes")])}
    if available("appendix"){pagebreak(weak:true);sect("Appendix","appendix")}
    private()
    public()
    refs()
    if mode=="review-copy"{
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named and ("cover-letter","response-to-reviewers").any(available){
        pagebreak(weak:true)
        sect("Cover letter","cover-letter")
        sect("Response to reviewers","response-to-reviewers")

      }
    }else{
      if available("supplement"){block(width:100%,text(size:10pt,style:"italic",[Supporting material is supplied separately.]))}
      if named and available("cover-letter"){block(width:100%,text(size:10pt,style:"italic",[A cover letter accompanies the submission.]))}
    }
  }
}
