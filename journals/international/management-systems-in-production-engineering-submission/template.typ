#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let part=meta.at("export_part",default:"manuscript")
  let au=if named{meta.authors}else{()}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:1.8pt,spacing:7.8pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[ ])
  show figure.caption:set text(size:11pt)
  show figure.caption:set block(width:100%,above:6pt,below:6pt,sticky:true)
  show figure.caption:set par(leading:2.8pt,spacing:2.8pt,first-line-indent:0pt)
  show figure.caption:set align(center)
  show figure:set block(width:120mm)
  set table(align:left+top,inset:4pt)
  show table:set text(size:11pt)
  show table:set par(leading:2.8pt,spacing:2.8pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt)
  let sec(label,key)=if has(s(key)){heading(numbering:none,label);s(key)}
  let authors()=if named {
    for a in au {
      block(sticky:true,above:6pt,below:2pt,strong(a.name))
      if has(a.at("affiliation",default:"")) {a.affiliation;parbreak()}
      if has(a.at("email",default:"")) {a.email;parbreak()}
      if has(a.at("orcid",default:"")) {[ORCID: #a.orcid];parbreak()}
    }
  }
  let app-heading(..n)=[Appendix #numbering("A.1",..n.pos())]
  let app-num(n)=[#numbering("A",calc.max(counter(heading).get().first(),1)).#n]
  let appendix()=if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:app-heading)
    show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:n=>[(#app-num(n))])
    s("appendix")
  }
  let plain-alt(x)=if x.func()==image{(x.at("alt",default:none),)}else if x.has("children"){x.children.map(plain-alt).flatten()}else if x.has("body"){plain-alt(x.body)}else{()}
  let txt(x)=if x==none {""}else if x.func()==text{x.text}else if x.has("children"){x.children.map(txt).join()}else if x.has("body"){txt(x.body)}else{""}
  if part=="alt-text" {
    set page(paper:"a4",flipped:true,margin:20mm,numbering:none)
    set text(size:10pt)
    set par(leading:3pt,spacing:5pt)
    set footnote.entry(separator:[])
    show footnote.entry:none
    let collect(content,ap:false)={
      set heading(numbering:app-heading) if ap
      show heading:it=>context{
        if ap and it.level==1{counter(figure.where(kind:image)).update(0)}
        [#metadata(counter(heading).at(it.location()))<mspe-section>]
      }
      show figure:it=>context{
        if it.kind==image{
          let p=oni-parts(it)
          let cap=if p==none {if it.caption==none{[]}else{it.caption.body}}else{p.title}
          let alt=plain-alt(if p==none{it.body}else{p.body})
          let n=counter(figure.where(kind:image)).at(it.location()).first()
          let h=counter(heading).at(it.location())
          pdf.artifact([#metadata((no:if ap{numbering("A.1",calc.max(h.first(),1),n)}else{str(n)},section:if ap{numbering("A",calc.max(h.first(),1))}else{[—]},caption:cap,alt:alt))<mspe-image>])
        }
      }
      show text:none
      show table:none
      show math.equation:none
      show footnote:none
      pdf.artifact(content)
    }
    collect({s("abstract");s("introduction");s("body");s("conclusion");s("figures");s("tables")})
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    collect(s("appendix"),ap:true)
    align(center,strong([Alt-text submission form]))
    align(center,meta.title)
    context {
      let rows=query(<mspe-image>).map(x=>x.value)
      if rows.len()>0 {
        table(columns:(1fr,1fr,3fr,4fr,3fr),align:left+top,stroke:.5pt,
          table.header([Chapter no.],[Figure no.],[Caption],[Alt text],[Long description (optional)]),
          ..rows.map(x=>(x.section,x.no,x.caption,if x.alt.len()==0{[Not supplied: add a meaningful description before submission.]}else{x.alt.map(a=>if a==none or a==txt(x.caption){[Not supplied: add a meaningful description before submission.]}else{a}).join([; ])},[])).flatten())
      }
    }
  }else {
    block(sticky:true,above:0pt,below:13.8pt,text(weight:"bold",upper(meta.title)))
    authors()
    sec([Abstract],"abstract")
    if meta.keywords_list.len()>0 {
      parbreak()
      [*Key words:* #meta.keywords_list.sorted().join("; ")]
    }
    sec([Introduction],"introduction")
    s("body")
    sec([Conclusions],"conclusion")
    s("figures")
    s("tables")
    if named{sec([Acknowledgements],"acknowledgements");sec([Funding],"funding")}
    sec([Conflict of interest],"competing-interests")
    if has(s("bib_manual")) or slots.at("bib_entries",default:()).len()>0 {
      heading(numbering:none,[References])
      s("bib_manual")
      oni-bib-default(entries:slots.at("bib_entries",default:()),mode:"grid",leading:1.8pt,entry-spacing:1.8pt)
    }
    appendix()
  }
}
