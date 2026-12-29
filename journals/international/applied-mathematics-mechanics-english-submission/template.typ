#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual=slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": latin-serif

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
  let sr=latin-serif.at(4)
  let n=9.96pt
  let lead=13.95pt
  let pagetop=74.99pt
  let w=145mm
  let tx(b,s:n)=text(font:sr,size:s,top-edge:s,bottom-edge:0pt,b)
  let short-t=if has(g("running_title")) {g("running_title")} else {meta.title}
  let short-a=if blind {""} else if has(g("running_authors")) {g("running_authors")} else if aa.len()>2 {name(aa.first())+" et al."} else {aa.map(name).join(" and ")}
  set document(title:meta.title,author:aa.map(name))
  set page(paper:"a4",margin:(top:pagetop,bottom:297mm - pagetop - 215mm,left:80.52pt,right:210mm - 80.52pt - w),
    header-ascent:8.79pt,header:context {
      set par(leading:0pt,spacing:0pt)
      let p=counter(page).get().first()
      if p>1 {
        let odd=calc.odd(p)
        let value=if odd {short-t} else {short-a}
        grid(columns:(18pt,1fr,18pt),align:(left,center,right),
          if not odd {tx(str(p),s:8.97pt)},
          if has(value) {block(width:100%,{set par(leading:1.99pt,spacing:1.99pt);tx(value,s:8.97pt)})},
          if odd {tx(str(p),s:8.97pt)})
        v(2.84pt)
        line(length:w,stroke:.5pt)
      }
    })
  set text(font:sr,size:n,top-edge:n,bottom-edge:0pt,lang:"en")
  set par(justify:true,first-line-indent:(amount:14.16pt,all:true),leading:lead,spacing:lead)
  set heading(numbering:"1.1")
  show heading:it=>block(width:100%,above:if it.level==1 {11.5pt} else {3.5pt},below:if it.level==1 {10.2pt} else {3.5pt},sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    let content={
      if it.numbering!=none {counter(heading).display(it.numbering);h(.68em)}
      it.body
    }
    tx(if it.level <= 2 {strong(content)} else {content},s:if it.level==1 {10.91pt} else {n})
  })
  let ap=state("amm-appendices",false)
  let eq(l,r)={
    if ap.at(l) {numbering("(A1)",counter(heading).at(l).at(0,default:1),r)}
    else {numbering("(1)",r)}
  }
  set math.equation(numbering:r=>eq(here(),r),number-align:right)
  show heading.where(level:1):it=>{
    context {if ap.get() {counter(math.equation).update(0)}}
    it
  }
  show ref:it=>{
    let t=it.element
    if t!=none and t.func()==math.equation {
      let l=t.location()
      link(it.target,[Eq. #eq(l,counter(math.equation).at(l).first())])
    } else {it}
  }
  set footnote.entry(indent:0pt,separator:line(length:42mm,stroke:.4pt),clearance:5pt,gap:2.5pt)
  show footnote.entry:set text(font:sr,size:8.97pt,top-edge:8.97pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.99pt,spacing:1.99pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[#h(.65em)])
  show figure.caption:it=>{
    set par(first-line-indent:0pt,justify:false,leading:1.99pt,spacing:1.99pt)
    tx([#strong[#it.supplement #it.counter.display(it.numbering)]#h(.65em)#it.body],s:8.97pt)
  }
  show table:set text(size:8.97pt,top-edge:8.97pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:1.99pt,spacing:1.99pt)
  set table(align:left,stroke:(x,y)=>if y==0 {(top:.55pt,bottom:.45pt)},inset:(x:4pt,y:2.2pt))
  show table: it=>block(breakable:true,stroke:(bottom:.55pt),it)
  let centerline(c,s:n,space:3.96pt)=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:space,spacing:space)
    tx(c,s:s)
  })
  let email(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let contacts=aa.filter(a=>a.at("corresponding",default:false)).filter(a=>has(a.at("email",default:"")))
  let note=if blind {[]} else if contacts.len()>0 or has(g("funding_statement")) {
    footnote(numbering:r=>"*",{
      if has(g("funding_statement")) {g("funding_statement");parbreak()}
      for a in contacts {
        [Corresponding author #name(a), E-mail: #email(a.email)]
        let tel=a.at("phone",default:a.at("telephone",default:""))
        if has(tel) {[, Tel.: #tel]}
        let fax=a.at("fax",default:"")
        if has(fax) {[, Fax: #fax]}
        parbreak()
      }
    })
  }
  v(81.41pt)
  centerline(strong([#meta.title#note]),s:11.96pt)
  if aa.len()>0 {
    v(17.64pt)
    centerline(aa.map(a=>{
      name(a)
      if keys.len()>0 {super(af(a).map(u=>str(keys.position(k=>k==u.name)+1)).dedup().join(","))}
    }).join([, ]),s:n)
    if keys.len()>0 {
      v(10.71pt)
      for (i,k) in keys.enumerate() {centerline([#str(i+1). #unit(k)],s:8.97pt,space:4.95pt);v(4.95pt)}
    }
  }
  v(27.96pt)
  pad(x:27.24pt,{
    set text(font:sr,size:8.97pt,top-edge:8.97pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:true,leading:12.95pt,spacing:12.95pt)
    let row(label,value)=if has(value) {
      block(width:100%,above:7pt,below:2pt,[#strong[#label]#h(1.05em)#value])
    }
    if "abstract" in slots {row("Abstract",slots.abstract)}
    if has(g("keywords_list")) {row("Key words",g("keywords_list").join(", "))}
    row("Chinese Library Classification",g("clc_code"))
    row("2010 Mathematics Subject Classification",g("msc_2010"))
  })
  v(12pt)
  {
    show regex("\\[[0-9][0-9,; –-]*\\]"):s=>super(s)
    slots.body
  }
  if not blind and "acknowledgements" in slots {
    block(width:100%,above:10pt,[#strong[Acknowledgements]#h(.8em)#slots.acknowledgements])
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    heading(level:1,numbering:none,[References])
    {
      set text(font:sr,size:8.97pt,top-edge:8.97pt)
      set par(first-line-indent:0pt,justify:true,leading:1.99pt,spacing:1.99pt)
      manual-and-structured-bib(slots,mode:"grid",entries:slots.bib_entries,leading:1.99pt,entry-spacing:1.99pt)
    }
  }
  if "appendix" in slots {
    ap.update(true)
    counter(heading).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):it=>block(width:100%,above:12pt,below:9pt,sticky:true,{
      counter(math.equation).update(0)
      set par(first-line-indent:0pt,justify:false)
      strong(tx([Appendix #counter(heading).display("A")#h(.65em)#it.body],s:10.91pt))
    })
    slots.appendix
  }
}
