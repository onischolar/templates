#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","cover","review-copy","supplement")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1.25in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  set footnote(numbering:"1")
  show heading:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"normal")
  show heading.where(level:4):set text(weight:"bold",size:11pt)
  show heading.where(level:5):set text(weight:"regular",style:"italic",size:11pt)
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(gap:7pt,clearance:12pt)
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,strong(meta.title)))}
  let kind()=if g("article_type",d:"article")=="analysis"{block(width:100%,align(center,[Analysis and Reflections]))}
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let author-notes()=if named{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    for (i,a) in authors.enumerate(){
      let fields=()
      let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
      if units.len()>0{fields.push(units.join("; "))}
      for (label,k) in (("Department","department"),("Location","location"),("Address","address"),("Telephone","phone"),("Email","email"),("ORCID","orcid"),("Present address","present_address"),("Biographical information","note")){
        let v=a.at(k,default:"")
        if has(v){fields.push([#label: #v])}
      }
      if a.at("corresponding",default:false){fields.push([Corresponding author])}
      let details={
        if fields.len()>0{fields.join([; ])}
        if i==0{
          let items=()
          for (l,k) in (("Author note","author-note"),("Biographical information","biography"),("Address for proofs","contact-details"),("Declaration of interests","conflicts"),("Acknowledgments","acknowledgements"),("Funding","funding")){
            if available(k){items.push([#strong(l): #s(k)])}
          }
          if items.len()>0{parbreak();items.join([ ])}
        }
      }
      block(width:100%,align(center,[#strong(a.name)#if has(details){footnote(numbering:n=>"*"*n,details)}]))
    }
    if authors.len()==0{
      for (l,k) in (("Author note","author-note"),("Biographical information","biography"),("Address for proofs","contact-details"),("Declaration of interests","conflicts"),("Acknowledgments","acknowledgements"),("Funding","funding")){
        sect(l,k)
      }
    }
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let front()={
    if available("abstract"){heading(numbering:none)[Summary];block(width:100%,below:15.6pt,s("abstract"))}
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let private()=if named{
    sect("Author contributions","author-contributions")
    sect("AI use disclosure","ai-disclosure")
    sect("AI use statement","ai-declaration")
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
  if mode=="title"{title();kind();author-notes();front();if named{private();public()}}
  else if mode=="cover"{if named{title();author-notes();sect("Cover letter","cover-letter");sect("Response to reviewers","response-to-reviewers")}}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");public();manual()}
  else{
    title();kind()
    if named{author-notes();counter(footnote).update(0)}
    front()
    s("body")
    s("tables")
    s("figures")
    if available("notes"){block(width:100%,[#strong[Additional explanatory material:] #s("notes")])}
    private()
    public()
    if not named{sect("AI use disclosure","ai-disclosure-blind");sect("AI use statement","ai-declaration-blind")}
    manual()
    if available("appendix"){pagebreak(weak:true);counter(heading).update(0);set heading(numbering:"A.1");set figure(numbering:n=>"A."+str(n));counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);let a=s("appendix");if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]};a}
    if mode=="review-copy"{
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
