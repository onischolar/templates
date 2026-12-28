#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  let blind = meta.is_blind
  let authors = if blind { () } else { meta.authors }
  let g(k, d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, "", [], [ ])
  if g("output_part",d:"article")=="supplement" {
    set document(title:meta.title,author:authors.map(a=>a.name))
    set page(paper:"us-letter",margin:1in,numbering:"1")
    set text(font:latin-serif,size:11pt,lang:"en",hyphenate:true)
    set par(leading:3pt,spacing:6pt,justify:true)
    align(center,text(size:15pt,weight:"bold",[Supplementary Material: #meta.title]))
    if authors.len()>0 {align(center,authors.map(a=>a.name).join(", "))}
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    if has(s("supplementary-material")) {s("supplementary-material")}
    if has(s("appendix")) {block(above:6pt,text(style:"italic")[The appendix remains in the Paper export; it is not part of this separate supplementary-material file.])}
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering:none)[References]
      if has(s("bibliography")) {render-bib(s("bibliography"),size:10pt,leading:3pt,entry-spacing:3pt,hanging-indent:12pt)}
      else {s("bib_manual")}
    }
    return
  }
  let units-of(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!="" {u.name_en} else {u.name}).filter(x=>x!="").dedup()
  let units = authors.map(units-of).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))

  set page(paper:"a4",margin:(left:42pt,right:44pt,top:72pt,bottom:100pt),columns:2,numbering:if blind{"1"}else{none},footer:context if blind{align(center,text(size:9pt,counter(page).display("1")))},footer-descent:10pt)
  set columns(gutter:18pt)
  set text(font:("Times New Roman",)+latin-serif,lang:"en",size:9pt,top-edge:.8em,bottom-edge:-.2em,hyphenate:true)
  set par(first-line-indent:(amount:9pt,all:false),leading:2pt,spacing:2pt,justify:true)
  let mark(u)=numbering("a",units.position(x=>x==u)+1)
  let contacts=authors.filter(a=>a.at("corresponding",default:false) and a.at("email",default:"")!="")
  let front={
    set par(first-line-indent:0pt,leading:2pt,justify:false)
    v(10pt)
    align(center,text(size:20.7pt,weight:"bold",meta.title))
    v(13pt)
    if blind {
      if has(g("submission_id")) {align(center,text(size:11pt,[Paper \##g("submission_id")]))}
    } else if authors.len()>0 {
      align(center,text(size:11pt,weight:"bold",authors.map(a=>[#a.name#if units-of(a).len()>0 or a in contacts {super(units-of(a).map(mark).join(",")+(if a in contacts {"*"}else{""}))}]).join(", ",last:" and ")))
      v(8pt)
      for u in units {align(center,text(size:11pt,[#super(mark(u)) #u]))}
      let orcids=authors.filter(a=>a.at("orcid",default:"")!="").map(a=>[ORCID (#a.name): #a.orcid])
      if orcids.len()>0 {align(center,text(size:11pt,orcids.join(", ")))}
    }
  }
  place(top+left,scope:"parent",float:true,clearance:32pt,block(width:100%,front))
  if contacts.len()>0 {
    place(bottom+left,scope:"column",float:true,clearance:3pt,block(width:100%,{
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:1pt)
      for a in contacts {[\* Corresponding Author. Email: #link("mailto:"+a.email,a.email).];linebreak()}
    }))
  }
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:11pt,weight:"bold")
  show heading.where(level:1):set block(above:10pt,below:5pt,sticky:true)
  show heading.where(level:2):set text(size:11pt,weight:"bold")
  show heading.where(level:2):set block(above:8pt,below:4pt,sticky:true)
  show heading.where(level:3):set text(size:10pt,weight:"bold")
  show heading.where(level:3):set block(above:6pt,below:3pt,sticky:true)
  show heading.where(level:4):set text(size:9pt,weight:"bold")
  if has(s("abstract")) {block(below:7pt,{set par(first-line-indent:0pt);[*Abstract.* #s("abstract")]})}
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1pt)
  show figure.caption:it=>context block(width:100%,sticky:it.position==top,align(center,{
    set text(size:8pt)
    set par(first-line-indent:0pt,leading:1pt,justify:false)
    if it.numbering!=none {strong[#it.supplement #it.counter.display(it.numbering).];h(.7em)}
    it.body
  }))
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  set figure(gap:4pt)
  show table:set text(size:8pt)
  show table:set par(first-line-indent:0pt,leading:1pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1pt)
  slots.body
  if not blind and has(s("acknowledgements")) {heading(numbering:none)[Acknowledgements];s("acknowledgements")}
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:8pt,leading:1pt,entry-spacing:1pt,hanging-indent:12pt)} else if has(s("bib_manual")) {s("bib_manual")}
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  if has(s("supplementary-material")) { block(width:100%,above:6pt,text(style:"italic")[Supplementary material is not included in this article. Select Supplementary material to export it separately if the conference permits it.]) }
}
