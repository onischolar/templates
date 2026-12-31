#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","cover","cv","review-copy","supplement")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show image.where(alt:none):set image(alt:"Description not supplied.")
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
  set footnote.entry(gap:7pt,clearance:12pt)
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,strong(meta.title)))}
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let bio-note()=if named and ("author-note","biography","acknowledgements","funding","conflicts","author-contributions","ai-declaration","ai-disclosure").any(available){
    footnote(numbering:n=>"*")[#for (label,k) in (("Author note","author-note"),("Biography","biography"),("Acknowledgments","acknowledgements"),("Funding","funding"),("Conflicts of interest","conflicts"),("Author contributions","author-contributions"),("AI statement","ai-declaration"),("AI disclosure","ai-disclosure")){if available(k){[#strong(label): #s(k) #linebreak()]}}]
    counter(footnote).update(0)
  }
  let ident()=if named{
    set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
    for a in authors{
      let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
      block([#strong(a.name)#if a==authors.last(){bio-note()}#if units.len()>0{[, #units.join("; ")]}])
      let contacts=(("Department","department"),("Location","location"),("Address","address"),("Telephone","phone"),("Email","email"),("ORCID","orcid"),("Present address","present_address"),("Author note","note")).map(((label,k))=>{let v=a.at(k,default:"");if has(v){[#label: #v]}else{none}}).filter(has)
      if a.at("corresponding",default:false){contacts.push([Corresponding author])}
      if contacts.len()>0{block(contacts.join("; "))}

    }
    if has(g("word_count")){block([Word count: #g("word_count")])}
    sect("Contact details","contact-details")
  }
  let front()={
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let public()={
    sect("Ethics statement",if named{"ethics"}else{"ethics-blind"})
    sect("Data availability",if named{"data-availability"}else{"data-availability-blind"})
    sect("Data access restrictions",if named{"data-restriction"}else{"data-restriction-blind"})
  }
  let manual()=if available("bib_manual"){
    heading(numbering:none)[Additional references]
    s("bib_manual")
  }
  if mode=="title"{title();ident();front();if named{public()}}
  else if mode=="cover"{if named{title();sect("Cover letter","cover-letter");sect("Response to reviewers","response-to-reviewers")}}
  else if mode=="cv"{if named{title();if authors.len()>0{block(authors.map(a=>a.name).join(", "))};sect("Curriculum vitae","curriculum-vitae")}}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");public()}
  else{
    title()
    ident()
    front()
    s("body")
    s("tables")
    s("figures")
    if available("notes"){block(width:100%,[#strong[Additional explanatory material:] #s("notes")])}
    public()
    manual()
    if available("appendix"){pagebreak(weak:true);sect("Appendix","appendix")}
    if mode=="review-copy"{
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named and ("cover-letter","response-to-reviewers","curriculum-vitae").any(available){
        pagebreak(weak:true)
        sect("Cover letter","cover-letter")
        sect("Response to reviewers","response-to-reviewers")
        sect("Curriculum vitae","curriculum-vitae")
      }
    }else{
      if available("supplement"){block(width:100%,text(size:10pt,style:"italic",[Supporting material is supplied separately.]))}
      if named and ("cover-letter","curriculum-vitae").any(available){block(width:100%,text(size:10pt,style:"italic",[Cover letter and curriculum vitae are supplied separately.]))}
    }
  }
}
