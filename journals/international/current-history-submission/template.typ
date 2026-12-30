#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:if has(meta.title){meta.title}else{"Essay"},author:authors.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em,lang:"en",hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:.5in,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none},inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt)
  set footnote.entry(separator:none) if mode=="main"
  show footnote.entry:f=>context{if mode!="main" or not query(<inline-note>).any(x=>x.value==f.note.location()){f}}
  let title()=if has(meta.title){block(width:100%,text(size:16pt,weight:"bold",meta.title))}
  let byline()=if named and authors.len()>0{
    set par(first-line-indent:0pt)
    block(width:100%,authors.map(x=>x.name).join(", "))
    for x in authors{
      let units=x.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block([#x.name — #units.join("; ")])}
      if has(x.at("present_address",default:"")){block([#x.name — Present address: #x.present_address])}
      if has(x.at("note",default:"")){block([#x.name — #x.note])}
    }
  }
  let contact()=if named{
    for x in authors{
      let details=("email","address","phone","orcid").map(k=>x.at(k,default:"")).filter(has)
      if details.len()>0{block([#x.name — #details.join("; ")])}
    }
  }
  let sec(k,label,allow:true)=if allow and has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let editorial()={
    sec("author-note",[Author information],allow:named)
    sec("ai-declaration",[AI use disclosure],allow:named)
  }
  if mode=="cover"{title();byline();contact();sec("cover-letter",[Cover letter],allow:named);editorial();return}
  if mode=="cv"{byline();contact();sec("cv",[Curriculum vitae],allow:named);return}
  if mode=="response"{sec("reviewer-response",[Response to editors],allow:named);return}
  title()
  byline()
  if has(g("word_count")){block([Word count: #g("word_count")])}
  {
    show footnote:f=>context{if mode=="main"{pdf.artifact([#metadata(f.location())<inline-note>]);[ (#f.body)]}else{f}}
    if has(s("abstract")){{set par(first-line-indent:0pt);s("abstract")};parbreak()}
    s("body")
    s("figures")
    s("tables")
    sec("appendix",[Appendix])
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    render-bib(if has(s("bibliography")){s("bibliography")}else{s("bib_manual")},size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)
  }
  if mode=="complete"{
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
    editorial()
    sec("cover-letter",[Cover letter],allow:named)
    sec("cv",[Curriculum vitae],allow:named)
    sec("reviewer-response",[Response to editors],allow:named)
  }else{
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
    if named and has(s("ai-declaration")){sec("ai-declaration",[AI use disclosure],allow:named)}
  }
}
