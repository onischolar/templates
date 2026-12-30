#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let mode=g("document_part",d:"main")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:0pt,justify:false,leading:8.7pt,spacing:8.7pt)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-clearance:12pt) if g("line_numbers",d:false) and mode in ("main","complete")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  set table(align:left+top,inset:(x:4pt,y:3pt),stroke:(_,y)=>(top:if y==0{.6pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table:set par.line(numbering:none)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table.cell:set footnote(numbering:"a")
  set figure(gap:6pt)
  show figure:set par.line(numbering:none)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(width:100%)
  set math.equation(numbering:"(1)")
  let part(k,title,allow:true)=if allow and has(s(k)){
    heading(numbering:none,title)
    s(k);parbreak()
  }
  let safe(k,title)=part(if named{k}else{k+"-blind"},title)
  let title()=if has(meta.title){block(width:100%,below:15pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
  let people()=if named{
    if authors.len()>0{
      block(width:100%,below:8pt,align(center,authors.map(a=>[
        #a.name#let ids=units(a).map(u=>str(orgs.position(v=>v==u)+1))
        #if ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}#if a.at("equal_contribution",default:false){super("†")}
      ]).join(", ")))
      for (i,u) in orgs.enumerate(){block(width:100%,below:3pt,align(center,[#super(str(i+1)) #u]))}
      for a in authors{
        if a.at("corresponding",default:false){block([*Correspondence:* #a.name#if has(a.at("email",default:"")){[, #a.email]}])}
        else if has(a.at("email",default:"")){block([#a.name: #a.email])}
        for (k,label) in (("orcid","ORCID"),("present_address","Present address"),("note","Author note")){
          if has(a.at(k,default:"")){block([#a.name — #label: #a.at(k)])}
        }
      }
      if authors.filter(a=>a.at("equal_contribution",default:false)).len()>1{block([† These authors contributed equally to this work.])}
    }
    if has(s("author-note")){s("author-note");parbreak()}
  }
  let front()={
    title()
    people()
    if has(g("running_title")){block([*Running title:* #g("running_title")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:1.5em)}else{s("bib_manual")}
  }
  let supplement()={
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    part("appendix",[Supplemental appendix])
    part("supplementary-information",[Supplemental Information])
  }
  if mode=="title-page"{front();return}
  if mode=="cover-letter"{title();if named{people();part("cover-letter",[Cover letter])};return}
  if mode=="supplement"{title();supplement();refs();return}
  front()
  part("core",[Core])
  part("abstract",[Abstract])
  if meta.keywords_list.len()>0{block(width:100%,below:8pt,[*Key Words:* #meta.keywords_list.join("; ")])}
  part("gene-accession-numbers",[Gene & Accession Numbers])
  s("body")
  s("tables");s("figures")
  part("figure-legends",[Figure legends])
  if named{
    part("funding",[Funding])
    part("author-contributions",[Author Contributions])
    part("acknowledgements",[Acknowledgements])
  }
  safe("data-availability",[Data availability])
  safe("ethics-approval",[Ethics approval])
  safe("consent",[Consent for publication])
  safe("competing-interests",[Competing interests])
  part("abbreviations",[Abbreviations])
  part("supplementary-note",[Supplemental Information])
  refs()
  if mode=="complete"{
    if has(s("appendix")) or has(s("supplementary-information")){pagebreak(weak:true);supplement()}
    if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}
  }else{
    if has(s("appendix")) or has(s("supplementary-information")){block(width:100%,above:8pt,[Supplemental Information is supplied separately.])}
    if named and has(s("cover-letter")){block(width:100%,above:8pt,[The cover letter is supplied separately.])}
  }
}
