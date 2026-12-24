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
  let n=12pt
  let lead=15.6pt
  let sr=latin-serif.at(1)
  let txt(body)=text(font:sr,size:n,top-edge:11.2pt,bottom-edge:.8pt,hyphenate:false,body)
  set document(title:meta.title,author:aa.map(name))
  set page(paper:"a4",margin:(x:90pt,y:72pt))
  set text(font:sr,size:n,top-edge:11.2pt,bottom-edge:.8pt,hyphenate:false,lang:"en")
  set par(justify:false,first-line-indent:(amount:21pt,all:true),leading:lead,spacing:lead+6pt)
  let hh(..d)={
    let v=d.pos()
    if v.len()==1 {numbering("1.",v.first())}
    else {v.map(str).join(".")}
  }
  set heading(numbering:hh)
  show heading:it=>block(width:100%,above:21.6pt,below:21.6pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    let lab={
      if it.numbering!=none {counter(heading).display(it.numbering);h(.34em)}
      it.body
    }
    if it.level==1 {strong(txt(lab))} else {emph(txt(lab))}
  })
  let in-app=state("aosl-appendix",false)
  let app-no(l)=counter(heading).at(l).at(0,default:1)
  let num(l,r)=if in-app.at(l) {numbering("A.1",app-no(l),r)} else {str(r)}
  let eq(l,r)=[(#num(l,r))]
  let visual(r)=context {num(here(),r)}
  set math.equation(numbering:r=>context {eq(here(),r)},number-align:right)
  set figure(numbering:visual)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show ref:it=>{
    let x=it.element
    if x!=none and x.func()==math.equation {
      let l=x.location()
      link(it.target,[Eq. #eq(l,counter(math.equation).at(l).first())])
    } else if x!=none and x.func()==figure and x.numbering!=none and x.kind in (image,table) {
      let l=x.location()
      // Full caption supplements remain unchanged by abbreviated textual pointers.
      let sup=if x.kind==image {[Fig.]} else {[Table]}
      link(it.target,[#sup #num(l,x.counter.at(l).first())])
    } else {it}
  }
  show figure.caption:it=>{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    align(left,[#strong[#it.supplement #it.counter.display(it.numbering)]. #it.body])
  }
  show table:set par(first-line-indent:0pt,justify:false,leading:3.6pt,spacing:3.6pt)
  set table(stroke:none,inset:(x:3pt,y:3.5pt))
  show table:it=>{
    let f=it.fields()
    let cells=f.remove("children")
    let head=cells.at(0,default:none)
    if head!=none and head.func()==table.header and it.stroke==none and not cells.any(c=>c.func() in (table.hline,table.vline)) {
      table(..f,
        table.header(repeat:head.fields().at("repeat",default:true),table.hline(stroke:1pt),..head.children,table.hline(stroke:1pt)),
        ..cells.slice(1),table.hline(stroke:1pt))
    } else {it}
  }
  set footnote.entry(indent:10pt,separator:line(length:38mm,stroke:.35pt))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
  {
    set par(first-line-indent:0pt,justify:false,leading:3.6pt,spacing:3.6pt)
    v(.9pt)
    block(width:100%,above:0pt,below:0pt,sticky:true,strong(txt(meta.title)))
    if aa.len()>0 {
      v(22.5pt)
      block(width:100%,above:0pt,below:0pt,{
        aa.map(a=>{
          let ia=af(a).map(u=>numbering("a",keys.position(k=>k==u.name)+1)).dedup()
          let corr=a.at("corresponding",default:false)
          name(a)
          if ia.len()>0 or corr {super(size:7pt,baseline:-4.7pt,[#ia.join(",")#if corr [\*]])}
        }).join([, ])
      })
      if keys.len()>0 {
        v(19.2pt)
        for (j,k) in keys.enumerate() {
          block(width:100%,above:0pt,below:3.6pt,[#super(size:7pt,baseline:-4.7pt,numbering("a",j+1))#emph(unit(k))])
        }
      }
    }
    let kw=g("keywords_list")
    if has(kw) {
      v(19.2pt)
      block(width:100%,above:0pt,below:3.6pt,sticky:true,strong[Keywords])
      par(first-line-indent:(amount:21pt,all:true),kw.join("; "))
    }
    let corr=aa.filter(a=>a.at("corresponding",default:false))
    if corr.len()>0 {
      v(19.2pt)
      for a in corr {
        let details=()
        if has(a.at("email",default:"")) {details.push(email(a.email))}
        let tel=a.at("phone",default:a.at("telephone",default:""))
        let fax=a.at("fax",default:"")
        if has(tel) {details.push([Tel. #tel])}
        if has(fax) {details.push([Fax #fax])}
        block(width:100%,above:0pt,below:3.6pt,[#strong[Corresponding author]: #name(a)#if details.len()>0 {[, #details.join([, ])]}])
      }
    }
  }
  if "abstract" in slots {
    v(25.9pt)
    heading(level:1,numbering:none,[Abstract])
    slots.abstract
  }
  slots.body
  if "appendix" in slots {
    in-app.update(true)
    counter(heading).update(0)
    set heading(numbering:"A.1")
    show heading.where(level:1):it=>{
      counter(math.equation).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      block(width:100%,above:21.6pt,below:21.6pt,sticky:true,{
        set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
        strong(txt([Appendix #counter(heading).display("A")#h(.34em)#it.body]))
      })
    }
    slots.appendix
    in-app.update(false)
  }
  let extra(label,body)=if has(body) {heading(level:1,numbering:none,label);par(body)}
  if not blind {
    extra([Funding],g("funding_statement"))
    if "acknowledgements" in slots {extra([Acknowledgments],slots.acknowledgements)}
    extra([Declaration of competing interest],g("competing_interests"))
    extra([Declaration of generative AI in scientific writing],g("ai_declaration"))
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    heading(level:1,numbering:none,[References])
    {
      set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead+6pt,hanging-indent:21pt)
      ({render-bib(slots.at("bib_manual", default: none), hanging-indent:21pt, leading:lead, entry-spacing:lead+6pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",hanging-indent:21pt,entries:slots.bib_entries,leading:lead,entry-spacing:lead+6pt)}})
    }
  }
}
