#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults.with(quote-inset:(left:.5in,right:.5in))
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let kind=meta.at("article_type",default:"research")
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading:set par(first-line-indent:0pt)
  show quote.where(block:true):set text(style:"normal")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote(numbering:"1")
  show footnote:f=>if f.numbering!="1"{f}else{
    counter("sts-note").step()
    context{
      let n=counter("sts-note").get().first()
      [#super(numbering("i",n))#metadata((n:n,body:f.body))<sts-note>]
    }
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>if e.note.numbering!="1"{e}
  let sec(t,k)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  if has(meta.title){block(width:100%,below:lead,align(left,text(size:16pt,weight:"bold",meta.title)))}
  if named{
    for a in people{
      block(a.name)
      for u in a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup(){block(u)}
      if has(a.at("email",default:"")){block(a.email)}
    }
  }
  if kind=="discussion"{block([Discussion paper])}
  sec("Abstract","abstract")
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  s("body")
  s("figures")
  s("tables")
  if has(s("appendix")){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  if named{sec("Acknowledgements","acknowledgements");sec("Funding","funding")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  context{
    let entries=query(selector(<sts-note>).before(here()))
    if entries.len()>0 or has(s("notes")){
      heading[Notes]
      for m in entries{block(width:100%,[#numbering("i",m.value.n) #m.value.body])}
      s("notes")
    }
  }
  sec("Supplementary material","supplement")
}
