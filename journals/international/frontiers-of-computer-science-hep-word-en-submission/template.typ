#import "/__oni__/bib.typ": render-bib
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
  let email(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let surname(a)={
    let nm=name(a)
    let f=a.at("family_name",default:"")
    if has(f) and nm.ends-with(" "+f) {nm.slice(0,nm.len() - f.len())+upper(f)} else {nm}
  }
  let serif=latin-serif.at(1)
  let n=9pt
  let pitch=12.5pt
  let lead=pitch - n
  let to(c,s:n,weight:"regular")=text(font:serif,size:s,top-edge:s,bottom-edge:0pt,weight:weight,c)
  set document(title:meta.title,author:aa.map(name))
  set columns(gutter:11.3pt)
  set page(width:612pt,height:283.1mm,margin:(top:51.4pt,bottom:28pt,left:51.1pt,right:51.1pt),
    columns:2,header:none,footer:none)
  set text(font:serif,size:n,top-edge:n,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:lead,first-line-indent:11.05pt,justify:true)
  set heading(numbering:"1.1")
  let hd(c,a:8pt,b:4pt,bold:true)=block(width:100%,above:a,below:b,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    to(c,weight:if bold {"bold"} else {"regular"})
  })
  show heading:it=>context hd({
    if it.level==1 {text(font:latin-sans.at(2),size:11pt,top-edge:9pt,bottom-edge:0pt,fill:rgb("#003B7A"),"■");h(1pt)}
    if it.numbering!=none {counter(heading).display(it.numbering);h(.85em)}
    it.body
  },bold:it.level==1)
  set math.equation(numbering:"(1)",number-align:right+bottom)
  set footnote(numbering:"1)")
  set footnote.entry(indent:0pt,separator:line(length:24%,stroke:.45pt),gap:2pt,clearance:8pt)
  show footnote.entry:set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
  show footnote.entry:set par(leading:2.2pt,spacing:2.2pt,first-line-indent:0pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure:it=>context {
    if it.scope=="parent" and it.placement!=none {it;place.flush()}
    else if it.kind==image and measure(it.body).width>249.25pt {
      place(top+center,scope:"parent",float:true,it);place.flush()
    } else {it}
  }
  show figure.where(kind:table): f => {
    if f.scope=="parent" and f.placement!=none { f; place.flush() }
    else {
      if f.caption!=none {block(width:100%,sticky:true,below:f.gap,align(left,f.caption))}
      set align(center)
      show block:set block(breakable:true)
      f.body
    }
  }
  show figure.caption:it=>{
    set par(justify:false,first-line-indent:0pt,leading:2.2pt,spacing:2.2pt)
    if it.kind == image { block(width:100%,align(left,to([#strong[#it.supplement #it.counter.display(it.numbering)] #it.body],s:8pt))) } else { block(width:100%,sticky:true,align(left,to([#strong[#it.supplement #it.counter.display(it.numbering)] #it.body],s:8pt))) }
  }
  show table:set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:2.2pt,spacing:2.2pt)
  set table(stroke: (_, y) => if y == 0 { (top: .7pt, bottom: .5pt) }, inset:(x:3pt,y:3pt))
  show table: it => block(breakable: true, stroke: (bottom: .7pt), it)
  let row(c,s:n,p:pitch,j:false)=block(width:100%,above:0pt,below:0pt,{
    set text(font:serif,size:s,top-edge:s,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:j,leading:p - s,spacing:p - s)
    set align(left)
    c
  })
  place(top+center,scope:"parent",float:true,clearance:0pt,block(width:509.8pt,{
    v(35.3pt)
    row(strong(meta.title),s:18pt,p:20pt)
    if aa.len()>0 {
      let eq=a=>a.at("equal_contribution",default:false)==true
      let equal-list=aa.filter(eq)
      let marked=a=>equal-list.len()>1 and eq(a)
      v(8.5pt)
      row(aa.map(a=>{
        let ix=af(a).map(u=>str(keys.position(k=>k==u.name)+1)).dedup()
        [#surname(a)#if ix.len()>0 or marked(a) {super([#ix.join(",")#if marked(a) {text("*")}])}]
      }).join([, ]),s:10pt,p:13pt)
      v(12.35pt)
      for (i,k) in keys.enumerate() {
        row(text(fill:rgb("#4C4C4C"),[#str(i+1). #unit(k)]))
        v(3.55pt)
      }
      let em=aa.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))).map(a=>email(a.email))
      if em.len()>0 or equal-list.len()>1 {
        v(26.7pt)
        row(text(fill:rgb("#4C4C4C"),[
          #if em.len()>0 [E-mail: #em.join([, ])]
          #if equal-list.len()>1 [\* These authors contributed equally to this work.]
        ]))
        v(21.3pt)
      } else {v(12pt)}
    } else {v(15pt)}
    if "abstract" in slots {
      v(9pt)
      row(strong([Abstract]));v(3.55pt)
      pad(right:50.9pt,row(slots.abstract,j:true))
    }
    v(1.25pt)
  }))
  if has(g("keywords_list")) {
    hd([Key words],a:4pt,b:4pt)
    row(g("keywords_list").join(", "))
    v(8pt)
  }
  if "symbols" in slots {hd([Nomenclature]);slots.symbols}
  slots.body
  if not blind {
    if "acknowledgements" in slots {hd([Acknowledgement]);slots.acknowledgements}
    if has(g("funding_statement")) or has(g("competing_interests")) {
      hd([Competing Interest])
      if has(g("competing_interests")) {par(g("competing_interests"))}
      if has(g("funding_statement")) {par(g("funding_statement"))}
    }
  }
  if "appendix" in slots {
    let a=slots.appendix
    counter(heading).update(0)
    let app-num(..n)={
      let ns=n.pos()
      if ns.len()==1 {[Appendix #numbering("A",ns.first())]}else{numbering("A.1",..ns)}
    }
    set heading(numbering:app-num,supplement:[Appendix])
    if not a.fields().at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1) {heading(numbering:none)[Appendix]}
    a
  }
  if (slots.bibliography not in (none,[])) {
    hd([References])
    {
      set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
      render-bib(slots.at("bib_manual", default: none), leading: 2pt, entry-spacing: 2pt);if slots.bib_entries.len()>0{oni-bib-default(entries:slots.bib_entries,mode:"grid",leading:2pt,entry-spacing:2pt)}
    }
  }
}
