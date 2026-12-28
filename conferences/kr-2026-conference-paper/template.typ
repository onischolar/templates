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

  set page(paper:"us-letter",margin:(x:54pt,top:54pt,bottom:90pt),columns:2,numbering:none)
  set columns(gutter:27pt)
  set text(font:("Times New Roman",)+latin-serif,lang:"en",size:10pt,top-edge:.8em,bottom-edge:-.2em,hyphenate:true)
  set par(first-line-indent:(amount:10pt,all:false),leading:1pt,spacing:1pt,justify:true)
  let front = {
    set par(first-line-indent:0pt,leading:2pt,justify:false)
    v(35pt)
    align(center,text(size:14pt,weight:"bold",meta.title))
    v(12pt)
    if blind {
      if has(g("content_areas")) {align(center,text(size:12pt,g("content_areas")))}
    } else if authors.len()>0 {
      align(center,text(size:12pt,weight:"bold",authors.map(a=>[#a.name#if units-of(a).len()>0 {super(units-of(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}]).join(", ")))
      if units.len()>0 {
        v(3pt)
        for (i,u) in units.enumerate() {align(center,text(size:12pt,[#super(str(i+1)) #u]))}
      }
      let emails=authors.map(a=>a.at("email",default:"")).filter(x=>x!="").dedup()
      if emails.len()>0 {v(2pt);align(center,text(size:12pt,emails.map(e=>link("mailto:"+e,e)).join(", ")))}
    }
  }
  context {
    let delta=calc.max(0pt,162pt-measure(front,width:504pt).height)
    place(top+left,scope:"parent",float:true,clearance:0pt,block(width:100%,{front;v(delta)}))
  }
  set heading(numbering:"1.1")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:10pt,below:4pt,sticky:true)
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:2):set block(above:8pt,below:3pt,sticky:true)
  show heading.where(level:2):set text(size:11pt,weight:"bold")
  show heading.where(level:3):set heading(numbering:none)
  show heading.where(level:3):it=>[#strong[#it.body]#h(1em)]
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:4):set text(size:10pt,weight:"bold")
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false)
  if has(s("abstract")) {
    block(above:0pt,below:7pt,{
      align(center,text(size:10pt,weight:"bold")[Abstract])
      v(6pt)
      block(inset:(x:10pt),{set text(size:9pt);set par(first-line-indent:0pt,leading:1pt,spacing:1pt);s("abstract")})
    })
  }
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1pt)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:bottom)
  set figure.caption(separator:[: ])
  set figure(gap:7pt)
  show table:set par(first-line-indent:0pt,leading:1pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1pt)
  oni-run-in-headings(slots.body,levels:(3,))
  if not blind and has(s("acknowledgements")) {heading(numbering:none)[Acknowledgements];s("acknowledgements")}
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    oni-run-in-headings(s("appendix"),levels:(3,))
  }
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:10pt,leading:1pt,entry-spacing:1pt,hanging-indent:10pt)} else if has(s("bib_manual")) {s("bib_manual")}
  }
  if has(s("supplementary-material")) { block(width:100%,above:6pt,text(style:"italic")[Supplementary material is not included in this article. Select Supplementary material to export it separately if the conference permits it.]) }
}
