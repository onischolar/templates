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
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:"1.1.1.")
  show heading:set par(first-line-indent:0pt,leading:8.7pt,justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show heading:set block(width:100%,above:24pt,below:8.7pt,sticky:true)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set footnote.entry(gap:7pt,clearance:12pt)
  let intro-note = (not named and available("conflicts-blind")) or (named and (authors.len()>0 or has(g("short_title")) or has(g("word_count")) or ("contact-details","author-note","acknowledgements","funding","conflicts","author-contributions","ai-disclosure","ai-declaration","biography").any(available)))
  set footnote(numbering:n=>str(if intro-note and mode in ("manuscript","review-copy"){n - 1}else{n}))
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,strong(meta.title)))}
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
    for a in authors{
      let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
      let fields=(( "Department","department"),("Location","location"),("Address","address"),("Telephone","phone"),("Email","email"),("ORCID","orcid"),("Present address","present_address"),("Author note","note")).map(((label,k))=>if has(a.at(k,default:"")){[#label: #a.at(k)]}else{none}).filter(v=>v!=none)
      let lines=(strong(a.name),)+units+fields
      if a.at("corresponding",default:false){lines.push([Corresponding author])}
      block(lines.join("; "))
    }
    if has(g("short_title")){block([Short title: #g("short_title")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    if available("contact-details"){block([Contact details: #s("contact-details")])}
  }
  let front()={
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let private()=if named{
    if available("author-note"){s("author-note");parbreak()}
    if available("acknowledgements"){[Acknowledgements: #s("acknowledgements")];parbreak()}
    if available("funding"){[Funding: #s("funding")];parbreak()}
    if available("conflicts"){[Competing interests: #s("conflicts")];parbreak()}
    if available("author-contributions"){[Author contributions: #s("author-contributions")];parbreak()}
    if available("ai-disclosure"){[AI use disclosure: #s("ai-disclosure")];parbreak()}
    if available("ai-declaration"){[AI use statement: #s("ai-declaration")];parbreak()}
    if available("biography"){[Author biography: #s("biography")];parbreak()}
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
  if mode=="title"{title();ident();front();if named{private();public()}}
  else if mode=="cover"{if named{title();ident();sect("Cover letter","cover-letter");sect("Response to reviewers","response-to-reviewers")}}
  else if mode=="cv"{if named{title();if authors.len()>0{block(authors.map(a=>a.name).join(", "))};sect("Curriculum vitae","curriculum-vitae")}}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");public();manual()}
  else{
    title()
    if intro-note{
      set par(first-line-indent:0pt)
      block(width:100%,align(center,[#authors.map(a=>a.name).join(", ")#footnote(numbering:n=>"*", if named{[#ident() #private()]}else{[Competing interests: #s("conflicts-blind")]})]))
    }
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
