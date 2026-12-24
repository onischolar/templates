#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in ("",none,[],())
  let blind=g("is_blind")==true
  let aa=if blind {()} else {meta.at("authors",default:())}
  let name(a)=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let author-name(a)={
    let family=a.at("family_name",default:"")
    let full=name(a)
    if has(family) and full.ends-with(family) {
      full.slice(0,full.len() - family.len())+upper(family)
    } else {full}
  }
  let af(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let units=aa.map(af).flatten()
  let keys=units.map(u=>u.name).dedup()
  let unit(k)={
    let u=units.find(u=>u.name==k and has(u.at("name_en",default:"")))
    if u==none {k} else {u.name_en}
  }
  let email(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let n=11pt
  let lead=5pt
  let font=latin-serif.at(1)
  let row(body)=text(font:font,size:n,top-edge:n,bottom-edge:0pt,body)
  set document(title:meta.title,author:aa.map(name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom,
    footer-descent:11mm)
  show align.where(alignment:center+bottom):set text(size:10pt)
  set text(font:font,size:n,top-edge:n,bottom-edge:0pt,lang:"en")
  set par(justify:true,first-line-indent:(amount:10mm,all:true),leading:lead,spacing:lead)
  set heading(numbering:"1.1.")
  show heading:it=>block(width:100%,above:16pt,below:16pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    strong(row({
      if it.numbering!=none {counter(heading).display(it.numbering);h(.48em)}
      it.body
    }))
  })
  set math.equation(numbering:"(1)",number-align:right,supplement:[eq.])
  show math.equation.where(block:true):set block(above:lead+16pt,below:lead+16pt)
  show ref:it=>{
    let x=it.element
    if x!=none and x.func()==math.equation and x.numbering!=none {
      link(it.target,[eq. #numbering(x.numbering,counter(math.equation).at(x.location()).first())])
    } else if x!=none and x.func()==figure and x.numbering!=none and x.kind in (image,table) {
      let l=x.location()
      let sup=if x.kind==image {[fig.]} else {[tab.]}
      link(it.target,[#sup #numbering(x.numbering,x.counter.at(l).first())])
    } else {it}
  }
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.caption:it=>{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    block(width:100%,sticky:it.kind==table,align(left,strong(it)))
  }
  show figure.where(kind:image):set block(above:lead,below:lead+16pt)
  show figure.where(kind:table):set block(above:lead+16pt,below:lead+16pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
  show figure.where(kind:table): set align(left)
  set table(inset:(x:3.5pt,y:3.5pt),stroke:.5pt)
  set footnote.entry(indent:0pt,separator:line(length:45mm,stroke:.45pt),clearance:6pt)
  show footnote.entry:set text(size:9pt,top-edge:9pt)
  show footnote.entry:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  let centerline(body)=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    block(width:100%,above:0pt,below:0pt,row(body))
  })
  centerline(strong(upper(meta.title)))
  if aa.len()>0 {
    v(16pt)
    centerline(strong(emph({
      aa.enumerate().map(((j,a))=>{
        let ai=af(a).map(u=>numbering("1",keys.position(k=>k==u.name)+1)).dedup()
        let corr=a.at("corresponding",default:false)
        author-name(a)
        if ai.len()>0 {super(ai.join(","))}
        if corr {super([\*])}
      }).join([, ])
    })))
    for (j,k) in keys.enumerate() {
      v(16pt)
      let contact-unit=aa.any(a=>a.at("corresponding",default:false) and af(a).any(u=>u.name==k))
      centerline([#super([#if contact-unit [\*]#numbering("1",j+1)])#h(.25em)#unit(k)])
    }
    for a in aa.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))) {
      v(16pt)
      centerline([#super[\*] Corresponding author; E-mail: #email(a.email)])
    }
  }
  let kw=g("keywords_list")
  if "abstract" in slots or has(kw) {
    v(16pt)
    pad(x:20mm,{
      set par(first-line-indent:0pt,justify:true,leading:lead,spacing:lead)
      if "abstract" in slots {
        block(width:100%,above:0pt,below:0pt,emph(slots.abstract))
      }
      if has(kw) {
        if "abstract" in slots {v(lead)}
        block(width:100%,above:0pt,below:0pt,[Key words: #emph(kw.join(", "))])
      }
    })
  }
  slots.body
  if "appendix" in slots {
    heading(level:1,numbering:none,[Appendix])
    slots.appendix
  }
  if not blind and ("acknowledgements" in slots or has(g("funding_statement"))) {
    heading(level:1,numbering:none,[Acknowledgment])
    if "acknowledgements" in slots {slots.acknowledgements}
    if has(g("funding_statement")) {par(g("funding_statement"))}
  }
  if "symbols" in slots {
    heading(level:1,numbering:none,[Nomenclature])
    {
      set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
      slots.symbols
    }
  }
  if (slots.bibliography not in (none,[])) {
    heading(level:1,numbering:none,[References])
    {
      set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
      render-bib(slots.at("bib_manual",default:none), leading: lead, entry-spacing: lead);if slots.bib_entries.len()>0{oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:lead,entry-spacing:lead)}
    }
  }
}
