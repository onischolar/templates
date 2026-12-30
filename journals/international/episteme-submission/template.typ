#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("ai-declaration","ai-methods"){k+"-blind"}else{k},default:[])
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:if has(meta.title){meta.title}else{"Manuscript"},author:authors.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em,lang:"en",hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:.5in,justify:false)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none},inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let sec(k,label,allow:true)=if allow and has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title()=if has(meta.title){align(center,block(width:100%,text(weight:"bold",meta.title)))}
  let author-info()=if named{
    set par(first-line-indent:0pt)
    for x in authors{
      block(width:100%,strong(x.name))
      let units=x.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      if x.at("corresponding",default:false){block([Corresponding author#if has(x.at("email",default:"")){[: #x.email]}])}
      else if has(x.at("email",default:"")){block([Email: #x.email])}
      if has(x.at("orcid",default:"")){block([ORCID: #x.orcid])}
      if has(x.at("present_address",default:"")){block([Present address: #x.present_address])}
      if has(x.at("note",default:"")){block(x.note)}
      if has(x.at("address",default:"")) and not units.any(u=>u==x.address){block([Address: #x.address])}
    }
    if authors.any(x=>x.at("equal_contribution",default:false)){block([Equal contribution: #authors.filter(x=>x.at("equal_contribution",default:false)).map(x=>x.name).join(", ")])}
  }
  let declarations()=if named{
    sec("acknowledgements",[Acknowledgments])
    sec("funding",[Funding disclosure])
    sec("ai-declaration",[AI use disclosure])
    if has(s("conflicts")) or g("conflict_status")=="none"{heading(numbering:none)[Competing interests];if has(s("conflicts")){s("conflicts")}else{[The author(s) declare none.]};parbreak()}
    sec("author-note",[Author note])

  }
  let abs()={
    if has(s("abstract")){heading(numbering:none)[Abstract];{set par(first-line-indent:0pt);s("abstract")};parbreak()}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    render-bib(if has(s("bibliography")){s("bibliography")}else{s("bib_manual")},size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)
  }
  if mode=="title"{title();author-info();declarations();return}
  if mode=="abstract"{title();if named{author-info()};abs();return}
  if mode=="cover"{title();author-info();sec("cover-letter",[Cover letter],allow:named);return}
  if mode=="response"{sec("reviewer-response",[Response to reviewers],allow:named);return}
  if mode=="supplement"{sec("supplementary",[Supplementary material]);return}
  title()
  author-info()
  if mode=="complete" and named{declarations();if has(s("body")) or has(s("abstract")){pagebreak(weak:true);title()}}
  if has(g("word_count")){block([Word count: #g("word_count")])}
  if mode=="complete"{abs()}else if has(s("abstract")) or meta.keywords_list.len()>0{block([The abstract and keywords are supplied separately.])}
  let pieces=s("body").at("children",default:(s("body"),))
  let at=pieces.position(h=>h.func()==heading and h.depth==1 and h.body in ([Method],[Methods],[Methodology],[Materials and Methods]))
  let cut=if at==none{pieces.len()}else{range(at+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)}
  let split=if cut==none{pieces.len()}else{cut}
  pieces.slice(0,split).join()
  if has(s("ai-methods")){block([#strong[AI use in methodology:] #s("ai-methods")])}
  pieces.slice(split).join()
  if mode!="complete" or not named{sec("ai-declaration",[AI use disclosure])}
  s("tables")
  s("figures")
  sec("appendix",[Appendix])
  bib()
  if mode=="complete"{sec("supplementary",[Supplementary material]);sec("cover-letter",[Cover letter],allow:named);sec("reviewer-response",[Response to reviewers],allow:named)}
  else{
    if has(s("supplementary")){block([Supplementary material is supplied separately.])}
    if named and ("acknowledgements","funding","conflicts","author-note").any(k=>has(s(k))){block([Author disclosures and acknowledgments are supplied on the separate title page.])}
  }
}
