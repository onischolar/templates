#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let apa-layout(p)={
    p.words
    if p.number!=none or p.title!=none{block(width:100%,sticky:true,below:6pt,[#if p.number!=none{strong(p.number);linebreak()}#if p.title!=none{emph(p.title)}])}
    if p.translated!=none{block(p.translated)}
    p.body
    if p.note!=none{block(p.note)}
    p.footnotes
  }
  show:oni-figures.with(layout:apa-layout)
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  counter(page).update(0)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:20pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  set figure.caption(position:top)
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){block(width:100%,[#strong[#label:] #value])}
  let title()=if has(meta.title){block(width:100%,sticky:true,align(center,strong(meta.title)))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let private-info()={
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      for u in units(a){u;parbreak()}
      if has(a.at("email",default:"")){pair(if a.at("corresponding",default:false){[Correspondence]}else{[Email]},a.email)}
    }
    pair([Address],g("correspondence_address"))
    field([Acknowledgments],s("acknowledgements"))
    field([Funding],s("funding"))
    field([Declaration of competing interests],s("conflict-of-interest"))
    field([Author contributions],s("author-contributions"))
  }
  let art-n(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let record-art(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=art-n(f)
    pdf.artifact([#metadata((kind:f.kind,n:n,lab:if f.numbering!=none{numbering(f.numbering,n)}else{none},numbering:f.numbering,supplement:f.supplement,origin:f.location(),body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    block(width:100%,align(center,[\[Insert #f.supplement #if f.numbering!=none{numbering(f.numbering,n)} about here\]]))
  }
  let record-table(t)=pdf.artifact([#metadata((kind:table,n:none,lab:none,numbering:none,supplement:[Table],origin:none,body:t,title:none,translated:none,note:none,footnotes:none))<submission-art>#block([\[Insert unnumbered table about here\]])])

  let replay(kind,legends:false,images-only:false)=context{
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
      if not legends{pagebreak(weak:true)}

      let caption=if item.n!=none {block(width:100%,below:6pt,sticky:true,[#strong[#item.supplement #item.lab]#linebreak()#if item.title!=none{emph(item.title)}])}
      if legends {caption;} else if kind==table {caption;item.body} else if images-only {if item.n!=none{block([#item.supplement #item.lab])};align(center,item.body)} else {caption;align(center,item.body);}
      if not images-only or kind==table {
        if item.translated!=none{block(item.translated)}
        if item.note!=none{block(item.note)}
        if item.footnotes!=none{item.footnotes}
      }
    }
  }
  let appendix()=if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"Appendix A.1",supplement:[Appendix])
    set figure(numbering:n=>numbering("A.1",counter(heading).get().at(0,default:1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().at(0,default:1),n))])
    show heading.where(level:1):h=>context{let letter=numbering("A",counter(heading).get().at(0,default:1));counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);pagebreak(weak:true);block(width:100%,above:15.6pt,below:15.6pt,sticky:true,align(center,[#strong[Appendix #letter]#if has(h.body){linebreak();strong(h.body)}]))}
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    if not pieces.any(x=>x.func()==heading and x.depth==1){heading(level:1,[])}
    material;parbreak()
  }

  title()
  if named{private-info()}
  if has(s("abstract")) or meta.keywords_list.len()>0{
    pagebreak(weak:true)
    field([Abstract],s("abstract"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let body-present=("body","tables","figures","appendix","bibliography","bib_manual","supplementary","supplementary-references").any(k=>has(s(k)))
  if body-present{
    pagebreak(weak:true)
    counter(heading).update(0)
    {
      show figure.where(kind:image):record-art
      show figure.where(kind:table):record-art
      show table:record-table
      s("body");s("tables");s("figures")
    }
    context{if query(<submission-art>).len()>0{block([Tables and figures appear after the references.])}}
    field([Data availability],s("data-availability"))
    let ai=if named{s("ai-disclosure")}else{s("ai-disclosure-blind")}
    heading(numbering:none)[Declaration of artificial intelligence use]
    if has(ai){ai}else if g("ai_status")=="not-used"{[No artificial intelligence was used by the authors in preparing this manuscript.]}else{[Not declared.]}
    refs()
    replay(table);replay(image)
    field([Figure legends],s("figure-legends"))
    appendix()
    if has(s("supplementary")) or has(s("supplementary-references")){pagebreak(weak:true);counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);set figure(numbering:"S1");set math.equation(numbering:"(S1)");field([Supplementary appendix material],s("supplementary"));field([Supplementary references],s("supplementary-references"))}
  }
}
