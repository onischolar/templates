#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  set par(first-line-indent:.5in,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(width:100%,above:12pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote(numbering:"1")
  show footnote:f=>if f.numbering!="1"{f}else{
    counter("mr-note").step()
    context{
      let n=counter("mr-note").get().first()
      [#super(link(label("mr-note-"+str(n)),str(n)))#metadata((n:n,body:f.body))<mr-note>]
    }
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>if e.note.numbering!="1"{e}
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
  if named{for a in people{
    block(width:100%,align(center,a.name))
    for v in a.at("affiliation_list",default:()){block(width:100%,align(center,v.name))}
    if has(a.at("email",default:"")){block(width:100%,align(center,a.email))}
  }}
  section("Abstract","abstract")
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  s("body")
  s("figures")
  s("tables")
  if present("appendix"){{
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
    counter(heading).update(0)
    s("appendix")
  }}
  if named{
    section("Acknowledgments","acknowledgements")
    section("Funding","funding")
    section("Author note","author-note")
  }
  context{
    let items=query(selector(<mr-note>).before(here()))
    if items.len()>0 or present("notes") or present("bib_manual"){
      heading(numbering:none,[Notes])
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      for m in items{
        block(width:100%,[#metadata(none)#label("mr-note-"+str(m.value.n))#str(m.value.n). #m.value.body])
      }
      if present("notes"){s("notes");parbreak()}
      s("bib_manual")
    }
  }
  section("Supplementary material","supplement")
}
