#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k) = slots.at(k,default:none)
  let g(k,d:"") = meta.at(k,default:d)
  let has(x) = x not in (none,[],[ ],"",())
  let named = not meta.is_blind
  let authors = if named {meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  let idx(a)=units(a).map(u=>orgs.position(x=>x.name==u.name)+1)
  let info=g("output",d:"paper")=="metadata"
  let face=("Times New Roman",)+latin-serif
  set document(title:meta.title,author:if info{authors.map(a=>a.name)}else{()})
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  set text(font:face,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:15pt)
  set heading(numbering:none)
  show heading:set text(font:face,size:12pt,weight:"regular")
  show heading:set block(above:15pt,below:15pt,sticky:true)
  show heading:set align(left)
  set figure(gap:6pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set table(inset:4pt)
  set math.equation(numbering:"(1)")
  if info {
    heading(numbering:none)[NEMO submission information]
    align(center,text(size:14pt,weight:"bold",meta.title))
    if named {
      for a in authors {
        block([#a.name#if has(a.at("affiliation",default:"")){[ — #a.affiliation]}])
      }
    }
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract")}
    if meta.keywords_list.len()>0{parbreak();block([Keywords: #meta.keywords_list.join(", ")])}
    if named and has(s("author-bio")) {heading(numbering:none)[Author biographies];s("author-bio")}
    let omitted=(("Body","body"),("Appendix","appendix")).filter(x=>has(s(x.last()))).map(x=>x.first())
    if omitted.len()>0{block(width:100%,above:6pt,text(style:"italic")[Not included in the NEMO submission information file: #omitted.join(", "). Select Submission paper to inspect the material.])}
  }else{
    block(width:100%,below:15pt,pad(x:.5in,align(center,text(size:14pt,weight:"bold",meta.title))))
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract")}
    if meta.keywords_list.len()>0{parbreak();block([Keywords: #meta.keywords_list.join(", ")])}
    slots.body
    if named and has(s("acknowledgements")){heading(numbering:none)[Acknowledgments];s("acknowledgements")}
    if has(s("ai-disclosure")){heading(numbering:none)[AI Use Statement];s("ai-disclosure")}
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:3pt,entry-spacing:3pt)}
    else if has(s("bib_manual")) {render-bib(s("bib_manual"),size:12pt,leading:3pt,entry-spacing:3pt)}
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  }
}
