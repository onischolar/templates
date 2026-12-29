#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in ("",none,[],())
  let blind=g("is_blind")==true
  let aa=if blind {()} else {meta.at("authors",default:())}
  let name(a)=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let af(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let units=aa.map(af).flatten()
  let keys=units.map(u=>u.name).dedup()
  let unit(k)={
    let u=units.find(u=>u.name==k and has(u.at("name_en",default:"")))
    if u==none {k} else {u.name_en}
  }
  let email(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let font=latin-serif.at(1)
  let n=10pt
  let pitch=11.55pt
  let lead=pitch - n
  let row(body,s:n)=text(font:font,size:s,top-edge:s,bottom-edge:0pt,body)
  set document(title:meta.title,author:aa.map(name))
  set page(paper:"a4",margin:(x:18mm,y:72pt),columns:2)
  set columns(gutter:22.9pt)
  set text(font:font,size:n,top-edge:n,bottom-edge:0pt,lang:"en")
  set par(justify:true,first-line-indent:(amount:15pt,all:true),leading:lead,spacing:lead)
  set heading(numbering:"1.1")
  show heading:it=>block(width:100%,above:if it.level==1 {2*pitch} else {pitch},below:if it.level==1 {18.45pt} else {lead},sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    strong(row({
      if it.numbering!=none {counter(heading).display(it.numbering);h(.45em)}
      it.body
    },s:if it.level==1 {14pt} else {n}))
  })
  set math.equation(numbering:"(1)",number-align:right,supplement:[Eq.])
  show ref:it=>{
    let x=it.element
    if x!=none and x.func()==math.equation and x.numbering!=none {
      link(it.target,[Eq. #numbering(x.numbering,counter(math.equation).at(x.location()).first())])
    } else {it}
  }
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
  show table:set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
  set table(inset:(x:3pt,y:2pt),stroke:(x,y)=>if y==0 {(top:.5pt,bottom:.5pt)})
  show table: it=>block(breakable:true,inset:(bottom:1pt),stroke:(bottom:.5pt),it)
  show footnote.entry:set text(size:8pt,top-edge:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt)
  let front(body,s:n)=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    block(width:100%,above:0pt,below:0pt,row(body,s:s))
  })
  place(top+center,scope:"parent",float:true,clearance:0pt,block(width:100%,{
    front(strong(meta.title),s:16pt)
    if aa.len()>0 {
      v(21.05pt)
      front(emph(aa.map(name).join(", ")))
      v(2.65pt)
      for k in keys {front(emph(unit(k)));v(2.65pt)}
      let mails=aa.map(a=>a.at("email",default:"")).filter(has).dedup()
      if mails.len()>0 {front(emph(mails.map(email).join([, ])))}
    }
    v(if aa.len()>0 {40.7pt} else {25.2pt})
  }))
  if "abstract" in slots {
    block(width:100%,above:0pt,below:18.45pt,sticky:true,align(center,strong(row([Abstract],s:14pt))))
    slots.abstract
  }
  if has(g("keywords_list")) {
    block(width:100%,above:pitch,below:0pt,[#strong[Keywords]: #g("keywords_list").join(", ")])
  }
  slots.body
  if "appendix" in slots {
    heading(level:1,numbering:none,[Appendix])
    slots.appendix
  }
  if not blind and "acknowledgements" in slots {
    heading(level:1,numbering:none,[Acknowledgments])
    slots.acknowledgements
  }
  if (slots.bibliography not in (none,[])) {
    heading(level:1,numbering:none,[References])
    render-bib(slots.at("bib_manual", default: none), leading: lead, entry-spacing: lead);if slots.bib_entries.len()>0{oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:lead,entry-spacing:lead)}
  }
  if not blind and "biography" in slots {
    heading(level:1,numbering:none,[Biographies])
    slots.biography
  }
}
