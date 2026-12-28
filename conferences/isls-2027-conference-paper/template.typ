#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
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
  set page(paper:"a4",margin:(x:1in,y:1.25in),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:false),leading:2pt,spacing:2pt,justify:true)
  set heading(numbering:none)
  show heading:set text(font:("Arial",)+latin-sans,size:10pt,weight:"regular")
  show heading:set block(width:100%,above:10pt,below:2pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(above:12pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):it=>underline(it)
  show figure.caption:set text(size:10pt)
  set figure.caption(separator:[: ])
  show figure.where(kind:table):set figure(gap:10pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set align(center)
  show figure.caption:set align(left)
  show table.cell:set text(size:10pt)
  let nc=counter("isls-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:it=>[]
  show footnote:it=>context{
    nc.step()
    context{
      let i=nc.get().first()
      [#metadata((index:i,body:it.body))<isls-endnote>#link(label("isls-endnote-"+str(i)),[(#i)])]
    }
  }
  if has(title){block(width:100%,below:14pt,sticky:true,align(center,text(font:("Arial",)+latin-sans,size:14pt,weight:"bold",title)))}
  if authors.len()>0{block(width:100%,below:10pt,align(center,{set par(first-line-indent:0pt,justify:false,leading:2pt);for a in authors{let email=a.at("email",default:"");[#a.name#if has(aff(a)){[, #aff(a)]}#if has(email){[, #email]}];linebreak()}}))}
  if has(s("abstract")){block(width:100%,above:10pt,below:10pt,inset:(x:.5in),{set par(first-line-indent:0pt,justify:true);[*Abstract:* #s("abstract")]})}
  if meta.keywords_list.len()>0{block(width:100%,below:10pt,inset:(left:.5in),{set par(first-line-indent:0pt,justify:false);[*Keywords:* #meta.keywords_list.join(", ")]})}
  slots.body
  if has(s("appendix")){heading(numbering:none)[Appendix];slots.appendix}
  context{
    let entries=query(<isls-endnote>).map(e=>e.value)
    if entries.len()>0 or has(s("notes")){
      heading(numbering:none)[Endnotes]
      set text(size:9pt)
      set par(first-line-indent:0pt,hanging-indent:.25in,leading:2pt,spacing:2pt,justify:true)
      for e in entries{block(width:100%,[#metadata(none)#label("isls-endnote-"+str(e.index));(#e.index) #e.body])}
      if has(s("notes")){s("notes")}
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    slots.at("bib_manual",default:none)
    if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:.5in,leading:2pt,entry-spacing:2pt)}
  }
  if named{sect([Acknowledgements],"acknowledgements")}
}
