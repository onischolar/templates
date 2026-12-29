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
  let n=10pt
  let lead=1.55pt
  let sr=latin-serif
  let tx(body,s:n)=text(font:sr,size:s,top-edge:s,bottom-edge:0pt,body)
  set document(title:meta.title,author:aa.map(name))
  set page(paper:"us-letter",margin:(x:46.8pt,y:50.4pt),columns:2)
  set columns(gutter:14.4pt)
  set text(font:sr,size:n,top-edge:n,bottom-edge:0pt,lang:"en")
  set par(justify:true,first-line-indent:(amount:10.1pt,all:true),leading:lead,spacing:lead)
  let hn(..nums)={
    let d=nums.pos()
    if d.len()==1 {numbering("I.",d.first())}
    else if d.len()==2 {numbering("A.",d.last())}
    else if d.len()==3 {numbering("1)",d.last())}
    else {none}
  }
  set heading(numbering:hn)
  show heading:it=>block(width:100%,above:if it.level==1 {12pt} else if it.level==2 {6pt} else {0pt},
    below:if it.level==1 {4pt} else if it.level==2 {3pt} else {0pt},sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    let label={
      if it.numbering!=none and it.level <= 3 {counter(heading).display(it.numbering);h(.55em)}
      it.body
      if it.level==3 [:]
    }
    if it.level==1 {align(center,smallcaps(tx(label)))}
    else {emph(tx(label))}
  })
  set math.equation(numbering:"(1)",number-align:right)
  set footnote.entry(indent:0pt,separator:line(length:35mm,stroke:.35pt),clearance:5pt,gap:3pt)
  show footnote.entry:set text(size:8pt,top-edge:8pt)
  show footnote.entry:set par(justify:true,first-line-indent:(amount:10.1pt,all:true),leading:1.2pt,spacing:1.2pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. #h(.4em)])
  show figure.caption:it=>{
    set text(size:8pt,top-edge:8pt)
    set par(first-line-indent:0pt,justify:true,leading:2pt,spacing:2pt)
    if it.kind==table {
      align(center,smallcaps([#it.supplement #it.counter.display(it.numbering) \ #it.body]))
    } else {it}
  }
  show table:set text(size:8pt,top-edge:8pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  set table(stroke:(x,y)=>if y==0 {(top:.45pt,bottom:.4pt)},inset:(x:3pt,y:2pt))
  show table: it=>block(breakable:true,stroke:(bottom:.45pt),it)
  let conjunction(values)={
    if values.len()==1 {values.first()}
    else if values.len()==2 {values.join([ and ])}
    else if values.len()>2 {[#values.slice(0,values.len() - 1).join([, ]), and #values.last()]}
  }
  let centerline(body,s:n)=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:3.25pt,spacing:3.25pt)
    tx(body,s:s)
  })
  place(top+center,float:true,scope:"parent",clearance:0pt,block(width:100%,{
    v(9pt)
    centerline(meta.title,s:24pt)
    if aa.len()>0 {
      v(17.5pt)
      centerline(conjunction(aa.map(a=>{
        let membership=a.at("membership",default:"")
        if has(membership) {[#name(a), #emph(membership)]} else {name(a)}
      })),s:11pt)
    }
    v(26pt)
  }))
  let contacts=aa.filter(a=>has(a.at("email",default:"")))
  let fund=g("funding_statement")
  let have-note=not blind and (keys.len()>0 or contacts.len()>0 or has(fund))
  let firstnote=if have-note {
    footnote(numbering:_=>[],{
      if has(fund) {fund;parbreak()}
      for k in keys {
        let group=aa.filter(a=>af(a).any(u=>u.name==k))
        [#conjunction(group.map(name)) #if group.len()==1 [is] else [are] with #unit(k).]
        parbreak()
      }
      for a in contacts {
        let corr=a.at("corresponding",default:false)
        if corr {[Corresponding author: ]}
        [#name(a) (#email(a.email)).]
        parbreak()
      }
    })
  }
  let kw=g("keywords_list")
  if "abstract" in slots or has(kw) {
    set text(size:9pt,top-edge:9pt,weight:"bold")
    set par(justify:true,first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
    if "abstract" in slots {
      block(width:100%,above:0pt,below:9.4pt,[#h(10.1pt)#emph[Abstract]—#slots.abstract#firstnote])
    }
    if has(kw) {
      let keywords=kw.join(", ")
      block(width:100%,above:0pt,below:6pt,[#h(10.1pt)#emph[Index Terms]—#keywords#if not keywords.ends-with(".") [.]#if "abstract" not in slots {firstnote}])
    }
  }
  if "abstract" not in slots and not has(kw) {firstnote}
  slots.body
  if "appendix" in slots {
    set heading(numbering:"A")
    counter(heading).update(0)
    heading(level:1,numbering:none,[Appendix])
    slots.appendix
  }
  if not blind and "acknowledgements" in slots {
    heading(level:1,numbering:none,[Acknowledgment])
    slots.acknowledgements
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    heading(level:1,numbering:none,[References])
    {
      set text(size:8pt,top-edge:8pt)
      set par(first-line-indent:0pt,justify:true,leading:1.2pt,spacing:1.2pt)
      ({render-bib((slots.at("bib_manual", default: none)), leading:1.8pt, entry-spacing:1.8pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:1.8pt,entry-spacing:1.8pt)}})
    }
  }
  if not blind and "biography" in slots {
    set text(size:8pt,top-edge:8pt)
    set par(first-line-indent:0pt,justify:true,leading:1.2pt,spacing:1.2pt)
    v(12pt)
    slots.biography
  }
}
