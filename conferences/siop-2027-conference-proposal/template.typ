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
  let kind=g("submission_type",d:"Poster")
  let named=not meta.is_blind and kind!="Poster"
  let authors=if named{meta.authors}else{()}
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:latin-sans,size:12pt)
  set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  let field(l,value)=if has(value){
    block(width:100%,above:12pt,below:2pt,sticky:true,l)
    [#value]
  }
  field("SUBMISSION TYPE",kind)
  field("TITLE",title)
  if kind!="Poster"{field("SHORTENED TITLE",g("short_title"))}
  field("ABSTRACT",s("abstract"))
  if named{field("CITATION",g("session_citation"))}
  field("WORD COUNT",g("word_count"))
  if has(s("reproducible-research")){field("Reproducible Research and/or Multidisciplinary Content",s("reproducible-research"))}
  if has(s("body")) or has(s("bibliography")) or has(s("bib_manual")) or has(s("appendix")){
    pagebreak(weak:true)
    set page(numbering:"1",number-align:top+right)
    set text(font:latin-sans,size:12pt)
    set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
    show heading.where(level:1):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
    show heading.where(level:2):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
    show heading.where(level:3):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
    show heading.where(level:1):set align(center)
    show heading.where(level:2):set align(left)
    show heading.where(level:3):set text(style:"italic",weight:"bold")
    show heading.where(level:4):h=>strong([#h.body. ])
    show heading.where(level:5):h=>strong(emph([#h.body. ]))
    oni-run-in-headings(s("body"),levels:(4,5))
    if named{sect("Acknowledgments","acknowledgements");sect("Funding","funding");sect("Author Contributions","author-contributions");sect("Conflicts of Interest","conflicts")}
    refs(size:12pt,lead:15.6pt,gap:15.6pt)
    sect("Appendix","appendix")
  }
}
