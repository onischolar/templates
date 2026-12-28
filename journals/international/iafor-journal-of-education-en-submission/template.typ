#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(d,k)={let x=d.at(k,default:"");if x==none {""} else {x}}
  let named=not meta.is_blind
  let au=if named {meta.authors} else {()}
  let face=(..latin-serif,..zh-serif).dedup()
  let lead=4.65pt
  let sing=2.6pt
  let full="abstract" in slots
  let sett(k)=lower(k.fields().at("text",default:""))
  let unit-text(a)={
    let u=a.at("affiliation_list",default:()).filter(x=>x.name!="")
    u.map(x=>{let en=get(x,"name_en");if en=="" {x.name} else {en}}).dedup().join("; ")
  }
  let cor=au.filter(a=>a.at("corresponding",default:false) and get(a,"email")!="")
  let soft(s)=s.replace(regex("[.@_-]"),m=>m.text+"\u{200b}")
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:none,header:none,footer:none)
  set text(font:face,size:12pt,top-edge:11.2pt,bottom-edge:0pt,lang:"en",region:"GB")
  set par(leading:lead,spacing:lead+15.85pt,first-line-indent:0pt,justify:true)
  set heading(numbering:none)
  let block-head(c,level:1,below:15.85pt)=block(width:100%,sticky:true,above:15.85pt,below:below,align(if level==1 {center} else {left},{
    set par(leading:lead,spacing:lead,justify:false)
    text(size:12pt,top-edge:11.2pt,weight:"bold",style:if level==3 {"italic"} else {"normal"},c)
  }))
  show heading.where(level:4): set heading(outlined:false,bookmarked:false)
  show heading.where(level:5): set heading(outlined:false,bookmarked:false)
  show heading.where(level:6): set heading(outlined:false,bookmarked:false)
  show heading: h=>{
    if h.level==1 and sett(h.body)=="introduction" {[]}
    else if h.level>3 {block(emph(h.body))}
    else {block-head(h.body,level:h.level)}
  }
  show ref: r=>if r.element!=none and r.element.func()==heading {link(r.target,r.element.body)} else {r}
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:72pt,stroke:.4pt),gap:4pt,clearance:8pt,indent:0pt)
  show footnote.entry: set text(size:10pt,top-edge:9.35pt)
  show footnote.entry: set par(leading:2.15pt,spacing:2.15pt,first-line-indent:0pt,justify:false)
  set figure(placement:none,numbering:"1",gap:8pt)
  show figure: set align(left)
  show figure.where(kind:image): set figure(supplement:[Figure])
  show figure.where(kind:table): set figure(supplement:[Table])
  show figure.where(kind:image): set figure.caption(position:top)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: cap=>if cap.kind in (image,table) {
    block(width:100%,sticky:true,breakable:false,align(left,{
      set par(leading:sing,spacing:sing,justify:false)
      if cap.numbering!=none {strong([#cap.supplement #context cap.counter.display(cap.numbering)]);linebreak()}
      emph(cap.body)
    }))
  } else {cap}
  set table(stroke:(_,y)=>(top:if y==0 {.5pt},bottom:if y==0 {.5pt}),inset:(x:5pt,y:3pt))
  show table:set par(leading:sing,spacing:sing,justify:false)
  let ruled-table(it)={
    set par(leading:sing,spacing:sing,justify:false)
    let cs=it.children
    let n=it.columns.len()
    let rules=cs.any(c=>c.func()==table.hline or c.func()==table.vline)
    let has-header=cs.any(c=>c.func()==table.header)
    let simple=cs.all(c=>c.func()==table.cell and c.fields().at("colspan",default:1)==1 and c.fields().at("rowspan",default:1)==1)
    if rules or n==0 {it}
    else {
      let a=it.fields()
      let _=a.remove("children")
      a.insert("stroke",none)
      if has-header {
        let _=a.insert("stroke",(_,y)=>(bottom:if y==0{.5pt}))
        table(..a,table.hline(y:0,stroke:.5pt),..cs,table.hline(stroke:.5pt))
      }
      else if simple and cs.len()>=n {
        let _=a.insert("stroke",(_,y)=>(bottom:if y==0{.5pt}))
        table(..a,table.hline(y:0,stroke:.5pt),table.header(..cs.slice(0,n)),..cs.slice(n),table.hline(stroke:.5pt))
      }
      else {table(..a,table.hline(y:0,stroke:.5pt),..cs,table.hline(stroke:.5pt))}
    }
  }
  show table:t=>{
    if t.children.any(x=>x.func()==table.hline or x.func()==table.vline or x.func()==table.footer or (x.func()==table.header and x.children.any(y=>y.func()==table.hline or y.func()==table.vline))) {t}else{align(center,block(breakable:true,stroke:(bottom:.5pt),t))}
  }
  show figure.where(kind:table): f => {
    let parts=oni-parts(f)
    if parts==none or parts.body.func()!=table {return f}
    let whole=block({
      set par(first-line-indent:0pt,hanging-indent:0pt)
      if parts.above and parts.caption!=none {parts.captions;v(figure.gap,weak:true)}
      align(left,ruled-table(parts.body))
      if not parts.above and parts.caption!=none {v(figure.gap,weak:true);parts.captions}
      if parts.note!=none {block(above:.35em,align(left,text(size:.85em,parts.note)))}
      parts.footnotes
    })
    if f.placement==none {whole}else{place(f.placement,scope:f.scope,float:true,whole)}
  }
  let cv(c,below:0pt)=block(width:100%,below:below,align(center,{
    set par(leading:sing,spacing:sing,justify:false)
    c
  }))
  if full {v(207pt)}
  cv(strong(meta.title),below:30.2pt)
  for a in au {
    let u=unit-text(a)
    cv([#a.name#if u!="" {linebreak();u}],below:16.4pt)
  }
  if full {
    pagebreak(weak:true)
    block-head([Abstract],below:16.4pt)
    block(width:100%,{
      set par(leading:sing,spacing:sing,justify:true,first-line-indent:0pt)
      slots.abstract
    })
    if meta.keywords_list.len()>0 {
      block(width:100%,above:16.4pt,below:15.85pt,{
        set par(leading:sing,spacing:sing,justify:false)
        [#emph[Keywords:] #meta.keywords_list.map(lower).join(", ")]
      })
    }
    if "body" in slots {pagebreak(weak:true)}
  }
  if "body" in slots {slots.body}
  if named and "acknowledgements" in slots {
    block-head([Acknowledgements])
    slots.acknowledgements
  }
  if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]) {
    pagebreak(weak:true)
    block-head([References])
    {
      set par(justify:false,first-line-indent:0pt)
      slots.at("bib_manual", default: none);oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:sing,entry-spacing:sing+6pt,hanging-indent:1.27cm)
    }
  }
  if "appendix" in slots {
    let count=counter("iafor-appendix")
    let appendix-number(n)=numbering("A1",calc.max(1,count.get().first()),n)
    let restart()={
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    restart()
    set figure(numbering:appendix-number)
    set math.equation(numbering:n=>[(#appendix-number(n))])
    let f=[].func()
    let children=if slots.appendix.func()==f {slots.appendix.children} else {(slots.appendix,)}
    let how-many=children.filter(c=>c.func()==heading and c.fields().at("level",default:c.fields().at("depth",default:1))==1).len()
    if how-many==0 {block-head([Appendix])}
    show heading.where(level:1): h=>{
      count.step()
      context if count.get().first()>1 {restart()}
      let label=if how-many>1 {[Appendix #context count.display("A")]} else {[Appendix]}
      block-head(if sett(h.body)=="appendix" {label} else {[#label #linebreak() #h.body]})
    }
    let first=children.position(c=>c.func()==heading and c.fields().at("level",default:c.fields().at("depth",default:1))==1)
    if first==none {slots.appendix}
    else {
      let prefix=children.slice(0,first)

      children.at(first)
      prefix.join()
      children.slice(first+1).join()
    }
  }
  if cor.len()>0 {
    for a in cor {
      let e=get(a,"email")
      block(width:100%,above:13.8pt,{
        set par(leading:sing,spacing:sing,justify:false)
        [#strong[Corresponding author:] #a.name #linebreak() #strong[Email:] #link("mailto:"+e,soft(e))]
      })
    }
  }
}
