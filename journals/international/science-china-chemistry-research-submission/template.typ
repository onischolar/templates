#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let mode=g("document_part",d:"main")
  let two=mode in ("main","complete") and g("columns",d:"two")=="two"
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let sans=("Calibri",)+latin-sans
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(left:33pt,right:31pt,top:72pt,bottom:49pt),numbering:"1",number-align:bottom+right)
  set page(columns:2) if two
  set columns(gutter:12pt)
  set text(font:latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:0pt,justify:true,leading:1.5pt,spacing:3pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3):set text(size:10pt,weight:"bold",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular",style:"italic")
  set table(align:left+top,inset:(x:3pt,y:2pt),stroke:(_,y)=>(top:if y==0{.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let part(k,label,allow:true)=if allow and has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let safe(k,label)=part(if named{k}else{k+"-blind"},label)
  let title()=if has(meta.title){block(width:100%,below:9pt,sticky:true,text(font:sans,size:18pt,weight:"bold",meta.title))}
  let people()=if named{
    if authors.len()>0{
      block(width:100%,below:7pt,text(size:10pt,weight:"bold",authors.map(a=>[
        #a.name#let ids=units(a).map(u=>str(orgs.position(v=>v==u)+1))
        #if orgs.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}#if a.at("equal_contribution",default:false){super("#")}
      ]).join(", ",last:" and ")))
      for (i,u) in orgs.enumerate(){block(width:100%,below:2pt,text(size:7.5pt,[#if orgs.len()>1{super(str(i+1));[ ]}#u]))}
      for a in authors{
        if a.at("corresponding",default:false){block(text(size:7.5pt,[*Corresponding author:* #a.name#if has(a.at("email",default:"")){[ (#a.email)]}]))}
        else if has(a.at("email",default:"")){block(text(size:7.5pt,[#a.name: #a.email]))}
        for (k,label) in (("orcid","ORCID"),("present_address","Present address"),("note","Author note")){
          if has(a.at(k,default:"")){block(text(size:7.5pt,[#a.name — #label: #a.at(k)]))}
        }
      }
      if authors.filter(a=>a.at("equal_contribution",default:false)).len()>1{block(text(size:7.5pt,[#text("#") These authors contributed equally to this work.]))}
    }
    if has(s("author-note")){s("author-note");parbreak()}
  }
  let front()={
    set par(justify:false,leading:2pt,spacing:3pt)
    block(width:100%,below:11pt,smallcaps(text(font:sans,size:11.5pt,g("article_type",d:"Articles"))))
    title()
    people()
    if has(s("abstract")){
      block(width:100%,above:10pt,below:6pt,text(size:9pt,[*Abstract* #s("abstract")]))
    }
    if meta.keywords_list.len()>0{block(width:100%,below:9pt,text(size:9pt,[*Keywords* #meta.keywords_list.join(", ")]))}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    block(width:100%,above:5pt,below:3pt,text(font:sans,size:7.5pt,weight:"bold")[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:7.5pt,leading:0.15*7.5pt,entry-spacing:0pt,hanging-indent:21pt)}else{set text(size:7.5pt);s("bib_manual")}
  }
  let toc()=if has(s("graphical-abstract")){
    heading(numbering:none)[Table of contents graphic]
    {
      show image:set image(width:80mm,height:60mm,fit:"contain")
      align(center,s("graphical-abstract"))
    }
  }
  let supplement()={
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    part("appendix",[Supporting appendix])
    part("supplementary",[Supporting information])
  }
  if mode=="title-page"{title();people();return}
  if mode=="toc-graphic"{toc();return}
  if mode=="cover-letter"{title();if named{people();part("cover-letter",[Cover letter]);part("related-publications",[Related publications]);part("suggested-reviewers",[Suggested reviewers]);part("opposed-reviewers",[Opposed reviewers])};return}
  if mode=="supplement"{title();supplement();refs();return}
  if two{place(top,scope:"parent",float:true,clearance:10pt,block(width:100%,front()))}else{front()}
  s("body");s("tables");s("figures")
  part("figure-legends",[Figure legends])
  {
    set text(size:7.5pt)
    set par(leading:0.15*7.5pt,spacing:4pt,justify:false)
    let note(k,label,allow:true)=if allow and has(s(k)){block(width:100%,above:4pt)[#text(font:sans,weight:"bold",label) #s(k)]}
    let dk=if named{"competing-interests"}else{"competing-interests-blind"}
    if has(s(dk)){note(dk,[Conflict of interest])}
    else if named and g("no_conflict",d:false){block([*Conflict of interest* The authors declare that they have no conflict of interest.])}
    if named and (has(s("acknowledgements")) or has(s("funding"))){
      block(width:100%,above:4pt)[#text(font:sans,weight:"bold")[Acknowledgments] #if has(s("funding")){s("funding");parbreak()}#if has(s("acknowledgements")){s("acknowledgements")}]
    }
    note("author-contributions",[Author contributions],allow:named)
    note(if named{"ethics-approval"}else{"ethics-approval-blind"},[Ethical approval])
    note(if named{"consent"}else{"consent-blind"},[Consent])
    note(if named{"data-availability"}else{"data-availability-blind"},[Data availability])
    note("ai-declaration",[Declaration of AI use])
    note("supplementary-note",[Supporting information])
  }
  refs()
  if mode=="complete"{
    set page(columns:1) if has(s("appendix")) or has(s("supplementary")) or has(s("graphical-abstract")) or (named and (has(s("cover-letter")) or has(s("related-publications")) or has(s("suggested-reviewers")) or has(s("opposed-reviewers"))))
    if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);supplement()}
    if has(s("graphical-abstract")){pagebreak(weak:true);toc()}
    if named and (has(s("cover-letter")) or has(s("related-publications")) or has(s("suggested-reviewers")) or has(s("opposed-reviewers"))){pagebreak(weak:true);part("cover-letter",[Cover letter]);part("related-publications",[Related publications]);part("suggested-reviewers",[Suggested reviewers]);part("opposed-reviewers",[Opposed reviewers])}
  }else{
    if has(s("appendix")) or has(s("supplementary")){block(width:100%,above:5pt)[Supporting information is supplied separately.]}
    if has(s("graphical-abstract")){block(width:100%,above:5pt)[The table of contents graphic is supplied separately.]}
    if named and (has(s("cover-letter")) or has(s("related-publications")) or has(s("suggested-reviewers")) or has(s("opposed-reviewers"))){block(width:100%,above:5pt)[The cover letter is supplied separately.]}
  }
}
