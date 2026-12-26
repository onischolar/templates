#import "/__oni__/prelude.typ": latin-serif, latin-sans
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
  let serif=latin-serif.at(1)
  let sans=latin-sans.at(2)
  let n=10pt
  let step=12pt
  let vf(c,s:n,face:serif)=text(font:face,size:s,top-edge:s,bottom-edge:0pt,c)
  set document(title:meta.title,author:aa.map(name))
  set columns(gutter:17.6pt)
  set page(paper:"a4",columns:2,margin:(top:70.5pt,bottom:27.5mm,x:15.2mm),
    footer-descent:31.76pt,footer:context align(right,vf(str(counter(page).get().first()),s:10pt)))
  set text(font:serif,size:n,top-edge:n,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:0pt,justify:true,leading:step - n,spacing:step - n)
  set heading(numbering:(..ns)=>ns.pos().map(str).join(".")+".")
  let heads(c,l:1,a:12pt,b:4pt)=block(width:100%,above:a,below:b,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    set text(font:sans,size:9pt,top-edge:9pt,bottom-edge:0pt,
      fill:if l==1 {rgb("#002060")} else {rgb("#58595B")})
    if l<=2 {strong(c)} else {emph(c)}
  })
  show heading:it=>context heads({
    if it.numbering!=none {counter(heading).display(it.numbering);h(.5em)}
    if it.level==1 {upper(it.body)} else {it.body}
  },l:it.level,a:if it.level<=2 {12pt} else {2pt},b:if it.level==1 {4pt} else {2pt})
  set math.equation(numbering:"(1)",number-align:right+bottom)
  show ref:it=>{
    let x=it.element
    if x!=none and x.func()==math.equation and x.numbering!=none {
      link(it.target,numbering(x.numbering,counter(math.equation).at(x.location()).first()))
    } else {it}
  }
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure:it=>context {
    if it.scope=="parent" and it.placement!=none {
      it
    } else if it.kind==image and measure(it.body).width>(179.6mm - 17.6pt)/2 {
      place(top+center,scope:"parent",float:true,it)
    } else {it}
  }
  show figure.caption:it=>{
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    if it.kind==table {
      block(width:100%,sticky:true,align(center,vf([#smallcaps[#it.supplement #it.counter.display(it.numbering)]: #it.body],s:8pt)))
    } else {
      align(center,vf([#it.supplement #it.counter.display(it.numbering). #it.body],s:8pt))
    }
  }
  show table:set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  set table(inset:(x:4pt,y:3pt),stroke:.5pt)
  let row(c,s:n,p:12pt,face:serif,just:false)=block(width:100%,above:0pt,below:0pt,{
    set text(font:face,size:s,top-edge:s,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:just,leading:p - s,spacing:p - s)
    c
  })
  place(top+center,scope:"parent",float:true,clearance:0pt,block(width:179.6mm,{
  row({set align(left);[BULLETIN OF THE POLISH ACADEMY OF SCIENCES#linebreak()TECHNICAL SCIENCES]},s:7pt,p:8.4pt,face:sans)
  v(32.65pt)
  align(center,row(strong(text(fill:rgb("#00386C"),meta.title)),s:22pt,p:25pt,face:sans))
  if aa.len()>0 {
    v(20.25pt)
    align(center,row(strong(aa.map(a=>{
      let ix=af(a).map(u=>str(keys.position(k=>k==u.name)+1)).dedup()
      [#name(a)#if ix.len()>0 {super(ix.join(", "))}]
    }).join([, ],last:[ and ])),s:10pt,p:12pt,face:sans))
    if keys.len()>0 {
      v(15.5pt)
      for (i,k) in keys.enumerate() {
        align(center,row([#super(str(i+1)) #unit(k)],s:8pt,p:10pt,face:sans))
        v(if i+1==keys.len() {13.75pt} else {14.95pt})
      }
    }
  } else {v(20.25pt)}
  if "abstract" in slots {
    row({set align(left);[#text(font:sans,weight:"bold")[Abstract.] #slots.abstract]},s:10pt,p:12pt,just:true)
    v(17pt)
  }
  if has(g("keywords_list")) {
    row({set align(left);[#text(font:sans,weight:"bold")[Key words:] #g("keywords_list").join("; ")]},s:10pt,p:12pt)
    v(26pt)
  }
  }))
  {
    {set par(first-line-indent:10pt);slots.body}
    if not blind and ("acknowledgements" in slots or has(g("funding_statement"))) {
      heads([ACKNOWLEDGEMENTS])
      if "acknowledgements" in slots {slots.acknowledgements}
      if has(g("funding_statement")) {par(g("funding_statement"))}
    }
    if "appendix" in slots {set par(first-line-indent:10pt);slots.appendix}
    if slots.bib_entries.len()>0 {
      heads([REFERENCES])
      {
        set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,justify:true,leading:1pt,spacing:1pt)
        slots.at("bib_manual", default: none)
        oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:1pt,entry-spacing:3.5pt)
      }
    } else if slots.bibliography not in (none,[]){heads([REFERENCES]);set text(size:8pt,top-edge:8pt,bottom-edge:0pt);set par(first-line-indent:0pt,justify:true,leading:1pt,spacing:1pt);slots.bibliography}
  }
}
