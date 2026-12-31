#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","cover","review-copy","supplement","proposal")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,leading:8.7pt,justify:false)
  show heading:set text(font:("Arial",)+latin-sans,size:12pt,weight:"bold")
  show heading.where(level:2):set text(weight:"regular",style:"normal")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:10pt,weight:"regular",style:"italic")
  show heading:set block(width:100%,above:24pt,below:8.7pt,sticky:true)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set footnote.entry(gap:7pt,clearance:12pt)
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,strong(meta.title)))}
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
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
    
    if has(g("word_count")){block([Word count: #g("word_count")])}
    sect("Contact details","contact-details")
  }
  let front()={
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
    if available("abstract"){heading(numbering:none)[Abstract];block(width:100%,below:8.7pt,s("abstract"))}
  }
  let private()=if named{
    sect("Author note","author-note")
    sect("Acknowledgments","acknowledgements")
    sect("Funding","funding")
    sect("Competing interests","conflicts")
    if not available("conflicts") and g("conflict_status",d:"declaration")=="none"{heading(numbering:none)[Competing interests];[The author(s) declare none.] }
    sect("Author contributions","author-contributions")
    sect("AI use disclosure","ai-disclosure")
    sect("AI use statement","ai-declaration")
    sect("Author biography","biography")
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
  if mode=="title"{title();ident();if named{private()}}
  else if mode=="proposal"{title();if named{ident()};if has(g("proposal_summary")){heading(numbering:none)[Proposal summary];g("proposal_summary")}else{front()}}
  else if mode=="cover"{if named{title();ident();sect("Cover letter","cover-letter");sect("Response to reviewers","response-to-reviewers")}}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");public();manual()}
  else{
    title()
    if named and (authors.len()>0 or ("author-note","acknowledgements","funding","conflicts","author-contributions","ai-declaration","ai-disclosure","biography","contact-details").any(available) or g("conflict_status",d:"declaration")=="none"){ident();private();pagebreak(weak:true);title()}
    front()
    s("body")
    s("tables")
    s("figures")
    if available("notes"){block(width:100%,[#strong[Additional explanatory material:] #s("notes")])}
    public()
    if not named{sect("AI use disclosure","ai-disclosure-blind");sect("AI use statement","ai-declaration-blind")}
    manual()
    if available("appendix"){pagebreak(weak:true);counter(heading).update(0);set heading(numbering:"A.1");set figure(numbering:n=>"A."+str(n));counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);let a=s("appendix");if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]};a}
    if mode=="review-copy"{
      if has(g("proposal_summary")){heading(numbering:none)[Proposal summary];g("proposal_summary")}
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named and ("cover-letter","response-to-reviewers").any(available){
        pagebreak(weak:true)
        sect("Cover letter","cover-letter")
        sect("Response to reviewers","response-to-reviewers")
        
      }
    }else{
      if available("supplement"){block(width:100%,text(size:10pt,style:"italic",[Supporting material is supplied separately.]))}
      if named and available("cover-letter"){block(width:100%,text(size:10pt,style:"italic",[Cover letter is supplied separately.]))}
    }
  }
}
