#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let s(k)=slots.at(k,default:none)
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let title=meta.title
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup().join("; ")
  let sect(label,k)=if has(s(k)){heading(numbering:none,label);s(k)}
  set document(title:title,author:authors.map(a=>a.name))
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show raw.where(block:true):oni-raw-block
  set page(paper:"a4",margin:(x:27.5mm,y:22.5mm),numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:18pt,all:true),leading:3pt,spacing:3pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(font:latin-sans,size:12pt,weight:"regular")
  show heading.where(level:1):set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:6):set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:3):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:15pt)
  show heading.where(level:1):h=>{set text(size:15pt);h}
  show heading.where(level:2):set text(size:13pt)
  show heading.where(level:4):it=>text(font:latin-sans,size:12pt,[#smallcaps(it.body). #h(.5em)])
  show heading.where(level:5):it=>text(font:latin-sans,size:12pt,[#it.body. #h(.5em)])
  show figure.caption:set text(size:11pt)
  show figure.caption:set align(left)
  set figure.caption(separator:[: ])
  show footnote.entry:set text(size:10pt)
  if has(title){block(width:100%,below:18pt,sticky:true,text(font:latin-sans,size:24pt,title))}
  if authors.len()>0{
    block(width:100%,below:18pt,{
      set text(font:latin-sans,size:12pt)
      set par(first-line-indent:0pt,justify:false,leading:3pt)
      grid(columns:(1fr,1fr,1fr),gutter:10pt,align:left+top,..authors.map(a=>block(width:100%,{text(size:14pt,a.name);if has(aff(a)){linebreak();aff(a)};let email=a.at("email",default:"");if has(email){linebreak();link("mailto:"+email,email)}})))
    })
  }
  if has(s("abstract")){block(width:100%,above:9pt,below:12pt,inset:(y:8pt),stroke:(top:.8pt,bottom:.8pt),{set text(size:11pt);set par(first-line-indent:0pt,justify:true);s("abstract")})}
  if meta.keywords_list.len()>0{block(width:100%,below:9pt,{set text(size:11pt);strong[Keywords:] ;[ #meta.keywords_list.join(", ")]})}
  oni-run-in-headings(slots.body,levels:(4,5))
  if has(s("appendix")){
    counter(heading).update(0)
    {
      set heading(numbering:"A.1",supplement:[Appendix])
      slots.appendix
    }
  }
  if named{sect([Acknowledgements],"acknowledgements");sect([Funding],"funding")}
  sect([Supporting Materials],"supporting-materials")
  sect([Declaration of Generative AI Software tools in the writing process],"ai-declaration")
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    slots.at("bib_manual",default:none)
    if slots.at("bib_entries",default:()).len()>0{set text(size:11pt);oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:18pt,leading:3pt,entry-spacing:3pt)}
  }
}
