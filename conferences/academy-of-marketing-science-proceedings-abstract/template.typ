#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], (), [ ])
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let aff(a) = a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup().join("; ")
  let title = g("title")
  let sect(c,k) = if has(s(k)) {heading(numbering:none,c);s(k)}
  let refs(size:12pt,lead:3pt,gap:3pt,hang:.5in) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering:none)[References]
      set text(size:size)
      slots.at("bib_manual",default:none)
      if slots.at("bib_entries",default:()).len()>0 {
        oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:hang,leading:lead,entry-spacing:gap)
      }
    }
  }
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show raw.where(block:true):oni-raw-block
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:none)
  set par(first-line-indent:0pt,leading:1.8pt,spacing:13.8pt,justify:true)
  show heading:set block(width:100%,above:13.8pt,below:6pt,sticky:true)
  let mode = g("output_part",d:"review-copy")
  if mode == "reference-list" {
    align(center, strong(title))
    [References review copy — not part of the one-page proceedings abstract.]
    refs()
    return
  }
  if mode == "review-copy" { [Complete review copy — not the one-page proceedings abstract.] }
  if has(title){block(width:100%,below:13.8pt,sticky:true,align(center,strong(title)))}
  show figure: set figure(alt: "Artwork omitted from the proceedings abstract. Select Complete review copy to see it.") if mode == "manuscript"
  show figure: f => if mode == "manuscript" {
    block([Figures and tables are not published with AMS abstracts. Select Complete review copy to view this item.])
  } else { f }
  show image: it => if mode == "manuscript" { [Images are not published with AMS abstracts. Select Complete review copy to view this item.] } else { it }
  show table: t => if mode == "manuscript" {
    pdf.artifact(block([Tables are not published with AMS abstracts. Select Complete review copy to view this item.]))
  } else { t }
  if authors.len()>0{
    block(width:100%,below:13.8pt,{
      set par(first-line-indent:0pt,leading:1.8pt,spacing:0pt,justify:false)
      align(center,authors.map(a=>[#a.name#if a.at("corresponding",default:false){text("*")}#if has(aff(a)){[, #aff(a)]}#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("email",default:"")){[, #a.email]}]).join(linebreak()))
    })
  }
  if has(s("abstract")) or has(s("body")){
    block(width:100%,below:13.8pt,sticky:true,align(center,strong[ABSTRACT]))
    if has(s("abstract")){s("abstract")}
    if has(s("body")){s("body")}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}
  }
  if mode == "manuscript" {
    if has(s("bibliography")) or has(s("bib_manual")) {
      block([References Available Upon Request])
      [Select Complete review copy or References review copy to view the full bibliography. It is not included in the published abstract.]
    }
  } else {
    refs()
  }
}
