#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": latin-serif, latin-sans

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
  let unit-mark(i)="*"*i
  let which=meta.at("journal",default:"jdr")
  let marked=which!="jrm"
  let title-list=(jdr:"Journal of Disaster Research",jrm:"Journal of Robotics and Mechatronics",
    ijat:"International Journal of Automation Technology",
    jaciii:"Journal of Advanced Computational Intelligence and Intelligent Informatics")
  let pub=title-list.at(which,default:title-list.jdr)
  let sz=10.5pt
  let step=12.1pt
  let serif=latin-serif.at(1)
  let showline(c,s:sz)=text(font:serif,size:s,top-edge:s,bottom-edge:0pt,c)
  set document(title:meta.title,author:aa.map(name))
  set columns(gutter:36pt)
  set page(paper:"a4",columns:2,margin:(top:83.4pt,bottom:89pt,x:17.5mm),
    header-ascent:25.6pt,header:context {
      if has(g("running_title")) {align(right,showline(g("running_title"),s:10.5pt))}
    },
    footer-descent:7.01pt,footer:context {
      set text(font:serif,size:8pt,top-edge:8pt,bottom-edge:0pt)
      v(0pt)
      align(center,showline(pub,s:10.5pt))
      v(.2pt)
      align(right,str(counter(page).get().first()))
    })
  set text(font:serif,size:sz,top-edge:sz,bottom-edge:0pt,lang:"en")
  set par(justify:true,first-line-indent:(amount:10.5pt,all:true),leading:step - sz,spacing:step - sz)
  set heading(numbering:(..ns)=>ns.pos().map(str).join(".")+".")
  let sec(c,s:12pt,a:14pt,b:4pt)=block(width:100%,above:a,below:b,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    strong(showline(c,s:s))
  })
  show heading:it=>context sec({
    if it.numbering!=none {counter(heading).display(it.numbering); h(.55em)}
    it.body
  },s:if it.level==1 {12pt} else {sz},a:if it.level==1 {14pt} else if it.level==2 {12pt} else {6pt},
    b:if it.level==1 {4pt} else {3pt})
  set math.equation(numbering:"(1)",number-align:right+bottom)
  show ref:it=>{
    let x=it.element
    if x!=none and x.func()==math.equation and x.numbering!=none {
      link(it.target,[Eq. #numbering(x.numbering,counter(math.equation).at(x.location()).first())])
    } else {it}
  }
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure.where(kind:image):it=>context {
    let own=(175mm - 36pt)/2
    if measure(it.body).width>own {pagebreak(weak:true);place(top+center,scope:"parent",float:true,it)} else {it}
  }
  show figure.where(kind:table):it=>{
    if it.scope=="parent" and it.placement!=none {pagebreak(weak:true)}
    it
  }
  show figure.caption:it=>{
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    align(center,showline([#strong[#it.supplement#if it.kind==table [.] #it.counter.display(it.numbering)] #it.body],s:9pt))
  }
  show table:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  set table(inset:(x:4pt,y:3pt),stroke:.25pt)
  let tx(c,s:sz,p:step,j:false)=block(width:100%,above:0pt,below:0pt,{
    set text(font:serif,size:s,top-edge:s,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:j,leading:p - s,spacing:p - s)
    c
  })
  let centerline(c,s:sz,p:step)=align(center,tx(c,s:s,p:p))
  place(top+center,scope:"parent",float:true,clearance:0pt,block(width:175mm,{
  if has(g("paper_type")) {tx({set align(left);strong(g("paper_type"))})}
  v(13pt)
  centerline(strong(meta.title),s:20pt,p:23pt)
  if aa.len()>0 {
    v(3.5pt)
    centerline(strong(aa.map(a=>{
      let ix=af(a).map(u=>unit-mark(keys.position(k=>k==u.name)+1)).dedup()
      let corr=marked and a.at("corresponding",default:false)
      name(a)
      if ix.len()>0 or corr {
        super((ix+if corr {("†",)} else {()}).join(","))
      }
    }).join([, ],last:[, and ])),s:12pt,p:15pt)
    v(10.05pt)
    for (i,k) in keys.enumerate() {
      centerline([#super(unit-mark(i+1))#unit(k)],s:9pt,p:12pt)
      let emails=aa.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))
        and af(a).first(default:(name:none)).name==k).map(a=>email(a.email))
      for e in emails {v(3.4pt);centerline([E-mail: #e],s:9pt,p:12pt)}
      v(3.4pt)
    }
    for a in aa.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")) and af(a).len()==0) {
      centerline([E-mail: #email(a.email)],s:9pt,p:12pt)
      v(3.4pt)
    }
    if marked and aa.any(a=>a.at("corresponding",default:false)) {
      centerline([#super[†]Corresponding author],s:9pt,p:12pt)
    }
  }
  v(21.4pt)
  }))
  {
    if "abstract" in slots {tx(strong(slots.abstract),s:10.5pt,p:12.1pt,j:true)}
    if has(g("keywords_list")) {
      if "abstract" in slots {v(12pt)}
      tx([#strong[Keywords:] #g("keywords_list").join(", ")],s:10.5pt,p:12.1pt)
    }
    slots.body
    if not blind and ("acknowledgements" in slots or has(g("funding_statement")) or has(g("ai_declaration"))) {
      sec([Acknowledgments],s:10.5pt,b:3pt)
      {
        set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt)
        if "acknowledgements" in slots {slots.acknowledgements}
        if has(g("funding_statement")) {par(g("funding_statement"))}
        if has(g("ai_declaration")) {par(g("ai_declaration"))}
      }
    }
    if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
      sec([References:],s:10.5pt,b:3pt)
      set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,justify:true,leading:1pt,spacing:1pt)
      manual-and-structured-bib(slots,mode:"grid",entries:slots.bib_entries,leading:1pt,entry-spacing:3.5pt)
    }
    if "appendix" in slots {slots.appendix}
  }
}