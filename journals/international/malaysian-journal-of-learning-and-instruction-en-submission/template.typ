#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(d,k)={let v=d.at(k,default:"");if v==none {""} else {v}}
  let named=not meta.is_blind
  let au=if named {meta.authors} else {()}
  let face=(..latin-serif,..zh-serif).dedup()
  let body-edge=10.3pt
  let lead=15pt
  let ak=("abstract_purpose","abstract_methodology","abstract_findings","abstract_significance")
  let af(a)=a.at("affiliation_list",default:()).filter(u=>u.name!="")
  let units=au.map(af).flatten()
  let name-at(k)={let e=units.find(u=>u.name==k and get(u,"name_en")!="");if e==none {k} else {e.name_en}}
  let soft(s)=s.replace(regex("[.@_-]"),m=>m.text+"\u{200b}")
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  set text(font:face,size:11pt,lang:"en",region:"GB",top-edge:body-edge,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:false),justify:false)
  set heading(numbering:none)
  let hb(c,level:1)=block(width:100%,sticky:true,above:lead,below:lead,align(if level==1 {center} else {left},{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    text(size:11pt,top-edge:body-edge,weight:"bold",style:if level>=3 {"italic"} else {"normal"},if level==1 {upper(c)} else {c})
  }))
  let structurals=(heading,figure,table,grid,block,list,enum,quote,pagebreak,colbreak)
  let indent-main(c)={
    let before-first=true
    let after-heading=false
    for el in c.fields().at("children",default:(c,)) {
      if after-heading and not before-first and el.func()!=parbreak and el!=[ ] and el.func() not in structurals {h(.5in)}
      if el.func()==heading {
        after-heading=el.depth==1
      } else if el.func()!=parbreak and el!=[ ] {
        before-first=false
        after-heading=false
      }
      el
    }
  }
  show heading: item=>{
    if item.level==5 {
      let s=item.body.fields().at("text",default:"")
      text(size:11pt,top-edge:body-edge,weight:"bold",style:"italic",item.body + (if s.ends-with(".") {[]} else {[.]})) + [ ]
    } else if item.level>5 {block(emph(item.body))}
    else {hb(item.body,level:item.level)}
  }
  show ref: r=>{
    let e=r.element
    if e!=none and e.func()==heading {link(r.target,e.body)}
    else if e!=none and e.func()==math.equation {context {
      let i=counter(math.equation).at(e.location()).first()
      link(r.target,[(#i)])
    }} else {r}
  }
  set math.equation(numbering:"(1)",number-align:right)
  set figure(numbering:"1",placement:none,gap:8pt)
  show figure.where(kind:image): set figure(supplement:[Figure])
  show figure.where(kind:table): set figure(supplement:[Table])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:table): it=>{
    show figure.caption: cap=>block(sticky:true,breakable:false,cap)
    it
  }
  show figure.caption: cap=>if cap.kind in (image,table) {
    block(sticky:cap.kind == table,width:100%,align(left,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      if cap.kind==table {
        if cap.numbering!=none {strong([#cap.supplement #context cap.counter.display(cap.numbering)]);linebreak()}
        emph(cap.body)
      } else {
        if cap.numbering!=none [#cap.supplement #context cap.counter.display(cap.numbering). ]
        cap.body
      }
    }))
  } else {cap}
  set table(stroke:(_,y)=>(top:if y==0 {.5pt}),inset:(x:5pt,y:3pt))
  show table:set par(first-line-indent:0pt)
  let ruled-table(it)={
    set par(first-line-indent:0pt)
    let cs=it.children
    let n=it.columns.len()
    let rules=cs.any(c=>c.func()==table.hline or c.func()==table.vline)
    let headed=cs.any(c=>c.func()==table.header)
    let simple=cs.all(c=>c.func()==table.cell and c.fields().at("colspan",default:1)==1 and c.fields().at("rowspan",default:1)==1)
    if rules or n==0 {it}
    else {
      let a=it.fields()
      let _=a.remove("children")
      a.insert("stroke",none)
      if headed {table(..a,table.hline(y:0,stroke:.5pt),..cs,table.hline(stroke:.5pt))}
      else if simple and cs.len()>=n {table(..a,table.hline(y:0,stroke:.5pt),table.header(..cs.slice(0,n)),table.hline(y:1,stroke:.5pt),..cs.slice(n),table.hline(stroke:.5pt))}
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
      align(center,ruled-table(parts.body))
      if not parts.above and parts.caption!=none {v(figure.gap,weak:true);parts.captions}
      if parts.note!=none {block(above:.35em,align(left,text(size:.85em,parts.note)))}
      parts.footnotes
    })
    if f.placement==none {whole}else{place(f.placement,scope:f.scope,float:true,whole)}
  }
  set footnote(numbering:"1")
  show footnote.entry: set text(size:10pt,top-edge:9.35pt)
  let front(c,weight:"regular",style:"normal")=block(width:100%,align(center,{
    set par(leading:16.4pt,spacing:16.4pt,first-line-indent:0pt)
    text(size:12pt,top-edge:11.2pt,weight:weight,style:style,c)
  }))
  front(upper(meta.title),weight:"bold")
  for a in au {
    front(a.name)
    let u=af(a).map(v=>v.name).dedup().map(name-at)
    if u.len()>0 {front(u.join("; "),style:"italic")}
    let e=get(a,"email")
    if e!="" {front(link("mailto:"+e,soft(e)),style:"italic")}
  }
  if "abstract" in slots or ak.any(k=>get(meta,k)!="") {
    hb([Abstract])
    block(width:100%,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      if "abstract" in slots {slots.abstract}
      let pieces=ak.map(k=>get(meta,k))
      for (i,v) in pieces.enumerate() {
        if v!="" [#strong(([Purpose],[Methodology],[Findings],[Significance]).at(i)): #v ]
      }
    })
  }
  if meta.keywords_list.len()>0 {
    block(width:100%,above:lead,below:lead,{
      set par(first-line-indent:0pt)
      [#strong[Keywords:] #meta.keywords_list.join(", ")]
    })
  }
  if "body" in slots {oni-run-in-headings(indent-main(slots.body),levels:(5,))}
  if named and "acknowledgements" in slots {
    hb([Acknowledgment])
    slots.acknowledgements
  }
  let ai=get(meta,if named {"ai_disclosure_named"} else {"ai_disclosure_blind"})
  if ai!="" {
    hb([Declaration of Generative AI Use])
    block(width:100%,ai)
  }
  if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]) {
    hb([References])
    slots.at("bib_manual", default: none);oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:lead,entry-spacing:lead,hanging-indent:.5in)
  }
  if "appendix" in slots {oni-run-in-headings(indent-main(slots.appendix),levels:(5,))}
}
