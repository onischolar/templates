#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show table:t=>align(center,block(breakable:true,t))
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right,header:none)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:12pt,spacing:12pt,first-line-indent:.5in)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context{
    set par(first-line-indent:0pt,justify:false,leading:8pt)
    let tag=if c.numbering==none{[]}else{[#c.supplement #c.counter.display(c.numbering). ]}
    align(center,strong([#tag#c.body]))
  }
  set table(stroke:.25pt,inset:(x:3.5pt,y:3pt))
  show table:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show table.header:set text(weight:"bold")
  set footnote.entry(gap:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set super(typographic:false,baseline:-2pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show raw.where(block:true):oni-raw-block
  show link:l=>{show regex("\\S{38,}"):x=>x.text.clusters().chunks(8).map(y=>y.join()).join(sym.zws);l}
  {
    set par(first-line-indent:0pt,leading:12pt,justify:false)
    align(center,text(size:18pt,weight:"bold",meta.title))
    if authors.len()>0{
      align(center,authors.map(a=>a.name).join(", ",last:if authors.len()==2{" and "}else{", and "}))
      for unit in authors.map(a=>a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()).flatten().dedup(){align(center,unit)}
      if "author-note" in slots{slots.at("author-note")}
    }
    if "abstract" in slots{block(above:12pt,sticky:true,strong[Abstract]);slots.abstract}
    if meta.keywords_list.len()>0{block(above:6pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  v(12pt)
  slots.body
  if not meta.is_blind and "acknowledgements" in slots{heading(numbering:none)[Acknowledgements];slots.acknowledgements}
  if slots.bibliography not in (none,[],[ ]){
    heading(numbering:none)[References]
    render-bib(slots.bibliography,leading:12pt,entry-spacing:12pt)
  }
  if "appendix" in slots{
    heading(numbering:none)[Appendix]
    {set heading(numbering:"A.1", supplement: [Appendix]);counter(heading).update(0);slots.appendix}
  }
}
