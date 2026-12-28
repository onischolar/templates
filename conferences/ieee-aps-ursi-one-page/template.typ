#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  let idx(u)=str(orgs.position(z=>z.name==u)+1)
  let face=("Times New Roman",)+latin-serif
  let authorline=authors.map(a=>{
    let indexes=units(a).map(u=>idx(u.name)).dedup()
    [#a.name#if indexes.len()>0{super("("+indexes.join(",")+")")}]
  }).join([, ])
  let affiliation(u)={
    let persons=authors.filter(a=>units(a).any(z=>z.name==u.name))
    let emails=persons.map(a=>a.at("email",default:"")).filter(has).dedup()
    let unit-site=u.at("url",default:"")
    [#text("("+idx(u.name)+")") #u.name#if has(unit-site){[, #unit-site]}#if emails.len()>0{[ (#emails.join("; "))]}]
  }
  let header-lines(z)={
    if authors.len()>0{
      block(width:100%,below:6pt,align(center,text(size:z,authorline)))
      for u in orgs{
        block(width:100%,below:0pt,align(center,text(size:z,affiliation(u))))
      }
      let orphan=authors.filter(a=>units(a).len()==0).map(a=>a.at("email",default:"")).filter(has).dedup()
      if orphan.len()>0 {block(width:100%,align(center,text(size:z,orphan.join("; "))))}
      if has(g("affiliation-websites")){block(width:100%,align(center,text(size:z,g("affiliation-websites"))))}
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))

  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:face,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:2pt,spacing:13pt,justify:true)
  show footnote.entry:set text(size:11pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  block(width:100%,below:13.8pt,align(center,text(size:12pt,weight:"bold",meta.title)))
  {set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    header-lines(12pt)}
  if authors.len()>0{v(13.8pt)}
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:5pt,sticky:true)
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:8pt,below:8pt)
  if has(s("abstract")){s("abstract");parbreak()}
  s("body")
  if not meta.is_blind and has(s("acknowledgements")){block(above:8pt,s("acknowledgements"))}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1")
    s("appendix")
  }
  if g("document_part",d:"abstract")=="proof" and (has(s("bibliography")) or has(s("bib_manual"))){
    heading(numbering:none)[References (review copy only)]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:2pt,entry-spacing:2pt)}
    else{s("bib_manual")}
  }else if has(s("bib_manual")){
    block(above:8pt)[A separate reference list is not accepted in the single-page abstract. Select Complete review copy to inspect it.]
  }
  context {
    if g("document_part",d:"abstract")=="abstract" and counter(page).get().first()>1 {block(width:100%,text(style:"italic")[The proceedings abstract must fit on one page. Shorten the manuscript before uploading.])}
  }
}
